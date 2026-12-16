//
//  SettingsViewController.swift
//  LoginApp
//
//  Created by Mananas on 03/12/2026.
//


import UIKit
import FirebaseAuth
internal import FirebaseFirestoreInternal

class SettingsViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
    }
    
    @IBAction func signOut(_ sender: Any) {
        do {
            try Auth.auth().signOut()
        } catch let signOutError as NSError {
            print("Error signing out: %@", signOutError)
        }
        
        // Salir al login
        self.navigationController?.navigationController?.popToRootViewController(animated: true)
    }
    
    
    @IBAction func deleteAccount(_ sender: Any) {guard let user = Auth.auth().currentUser else {
        print("No hay ningún usuario autenticado")
        return
    }
        
        let confirmAlert = UIAlertController(
            title: "Eliminar cuenta",
            message: "Esta acción es permanente y borrará tu cuenta y todas tus tareas. ¿Seguro que quieres continuar?",
            preferredStyle: .alert
        )
        
        confirmAlert.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        confirmAlert.addAction(UIAlertAction(title: "Eliminar", style: .destructive) { [weak self] _ in
            self?.performDelete(user: user)
        })
        
        present(confirmAlert, animated: true)
    }
    
    // 1. Borrar primero todas las tareas del usuario y luego la cuenta
    private func performDelete(user: User) {
        let userId = user.uid
        
        // Si este viewController es TaskListViewController, detenemos su listener activo
        if let taskVC = self as? TaskListViewController {
            taskVC.listener?.remove()
            taskVC.listener = nil
        }
        
        deleteAllTasks(forUserId: userId) { [weak self] error in
            guard let self = self else { return }
            
            if let error = error {
                print("Error al borrar las tareas del usuario: \(error.localizedDescription)")
                self.showErrorAlert(message: "No se pudieron eliminar tus tareas: \(error.localizedDescription)")
                return
            }
            
            self.deleteAuthUser(user: user)
        }
    }
    
    // Borra todos los documentos de "ToDos" con el userId indicado
    private func deleteAllTasks(forUserId userId: String, completion: @escaping (Error?) -> Void) {
        let db = Firestore.firestore()
        
        db.collection("ToDos")
            .whereField("userId", isEqualTo: userId)
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(error)
                    return
                }
                
                guard let documents = snapshot?.documents, !documents.isEmpty else {
                    // No hay tareas que borrar; continuamos directamente
                    completion(nil)
                    return
                }
                
                let batch = db.batch()
                for doc in documents {
                    batch.deleteDocument(doc.reference)
                }
                
                batch.commit { batchError in
                    completion(batchError)
                }
            }
    }
    
    // 2. Eliminar la cuenta de Firebase Auth (con manejo de reautenticación)
    private func deleteAuthUser(user: User) {
        user.delete { [weak self] error in
            guard let self = self else { return }
            
            if let error = error as NSError? {
                if AuthErrorCode(rawValue: error.code) == .requiresRecentLogin {
                    self.promptPasswordAndReauthenticate(user: user)
                } else {
                    print("Error al eliminar la cuenta: \(error.localizedDescription)")
                    self.showErrorAlert(message: error.localizedDescription)
                }
                return
            }
            
            self.navigateToLogin()
        }
    }
    
    private func promptPasswordAndReauthenticate(user: User) {
        guard let email = user.email, !email.isEmpty else {
            showErrorAlert(message: "Vuelve a iniciar sesión para confirmar tu identidad y eliminar la cuenta.")
            return
        }
        
        let alert = UIAlertController(
            title: "Confirma tu contraseña",
            message: "Por seguridad, introduce tu contraseña actual para eliminar la cuenta.",
            preferredStyle: .alert
        )
        
        alert.addTextField { textField in
            textField.placeholder = "Contraseña"
            textField.isSecureTextEntry = true
        }
        
        alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        alert.addAction(UIAlertAction(title: "Confirmar", style: .default) { [weak self, weak alert] _ in
            guard let self = self,
                  let password = alert?.textFields?.first?.text,
                  !password.isEmpty else { return }
            
            self.reauthenticateAndDelete(user: user, email: email, password: password)
        })
        
        present(alert, animated: true)
    }
    
    private func reauthenticateAndDelete(user: User, email: String, password: String) {
        let credential = EmailAuthProvider.credential(withEmail: email, password: password)
        
        user.reauthenticate(with: credential) { [weak self] _, error in
            guard let self = self else { return }
            
            if let error = error {
                print("Error al reautenticar: \(error.localizedDescription)")
                self.showErrorAlert(message: "No se pudo verificar tu contraseña: \(error.localizedDescription)")
                return
            }
            
            // Las tareas ya se borraron antes; ahora eliminamos la cuenta
            self.deleteAuthUser(user: user)
        }
    }
    
    private func showErrorAlert(message: String) {
        DispatchQueue.main.async {
            let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
            self.present(alert, animated: true)
        }
    }
    
    private func navigateToLogin() {
        DispatchQueue.main.async {
            self.navigationController?.navigationController?.popToRootViewController(animated: true)
        }
    }
}
