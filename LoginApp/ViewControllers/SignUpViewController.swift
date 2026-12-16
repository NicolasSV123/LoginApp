//
//  SignUpViewController.swift
//  LoginApp
//
//  Created by Mananas on 03/12/2026.
//

import UIKit
import FirebaseAuth

class SignUpViewController: UIViewController {
    
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var passwordRepeatTextField: UITextField!
    
    @IBOutlet weak var errorLabel: UILabel!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        errorLabel.textColor = .systemRed
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true
        // Do any additional setup after loading the view.
    }
    
    
    @IBAction func signUp(_ sender: Any) {let username = (usernameTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let password = passwordTextField.text ?? ""
        let passwordRepeat = passwordRepeatTextField.text ?? ""

        // Ocultar error anterior antes de validar
        hideError()

        guard !username.isEmpty, !password.isEmpty else {
            showError("Please enter an email and password.")
            return
        }

        guard password == passwordRepeat else {
            showError("Passwords do not match.")
            return
        }

        Auth.auth().createUser(withEmail: username, password: password) { [weak self] _, error in
            guard let self = self else { return }

            if let error = error as NSError? {
                DispatchQueue.main.async {
                    self.showError(self.friendlyErrorMessage(for: error))
                }
                return
            }

            DispatchQueue.main.async {
                self.hideError()
                print("User created succesfully")
                self.navigateToHome()
            }
        }
    }

    private func showError(_ message: String) {
        errorLabel.text = message
        errorLabel.isHidden = false
    }

    private func hideError() {
        errorLabel.text = nil
        errorLabel.isHidden = true
    }

    private func friendlyErrorMessage(for error: NSError) -> String {
        switch AuthErrorCode(rawValue: error.code) {
        case .emailAlreadyInUse:
            return "This email address is already in use."
        case .invalidEmail:
            return "Please enter a valid email address."
        case .weakPassword:
            return "Password is too weak (use at least 6 characters)."
        default:
            return error.localizedDescription
        }
    }

    func navigateToHome() {
        performSegue(withIdentifier: "NavigateToHome", sender: nil)
    }
}
