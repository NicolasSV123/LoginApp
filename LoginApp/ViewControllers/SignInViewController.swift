//
//  ViewController.swift
//  LoginApp
//
//  Created by Mananas on 02/12/2026.
//

import UIKit
import FirebaseAuth
import FirebaseCore
import GoogleSignIn

class SignInViewController: UIViewController {
    
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var errorLabel: UILabel!
    
    /*
    @IBOutlet var keyboardConstraint: NSLayoutConstraint!

    
    override func keyboardWillShow(_ notification: Notification) {
            keyboardConstraint.isActive = true
        }

        override func keyboardWillHide(_ notification: Notification) {
            keyboardConstraint.isActive = false
        }
        
        deinit {
            unregisterForKeyboardNotifications()
        }
    */
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        errorLabel.textColor = .systemRed
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true
        // Do any additional setup after loading the view.
        
        if Auth.auth().currentUser != nil{
            navigateToHome()
        }
    }
    
    @IBAction func signIn(_ sender: Any) {let username = (usernameTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let password = passwordTextField.text ?? ""

        hideError()

        guard !username.isEmpty, !password.isEmpty else {
            showError("Please enter your email and password.")
            return
        }

        Auth.auth().signIn(withEmail: username, password: password) { [weak self] _, error in
            guard let self = self else { return }

            if let error = error as NSError? {
                DispatchQueue.main.async {
                    self.showError(self.friendlyErrorMessage(for: error))
                }
                return
            }

            DispatchQueue.main.async {
                self.hideError()
                print("User signed in succesfully")
                self.navigateToHome()
            }
        }
    }
    
    @IBAction func signInWithGoogle(_ sender: Any){guard let clientID = FirebaseApp.app()?.options.clientID else { return }
        
        hideError()

        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config

        GIDSignIn.sharedInstance.signIn(withPresenting: self) { [weak self] result, error in
            guard let self = self else { return }

            if let error = error as NSError? {
                // Si el usuario cancela el popup de Google (-5), no es necesario mostrar un error grave
                if error.domain == kGIDSignInErrorDomain && error.code == GIDSignInError.canceled.rawValue {
                    return
                }
                DispatchQueue.main.async {
                    self.showError(error.localizedDescription)
                }
                return
            }

            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString else {
                DispatchQueue.main.async {
                    self.showError("Could not retrieve your Google account.")
                }
                return
            }

            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: user.accessToken.tokenString
            )
            self.signIn(with: credential)
        }
    }
    
    func signIn(with credential: AuthCredential) {Auth.auth().signIn(with: credential) { [weak self] _, error in
        guard let self = self else { return }

        if let error = error as NSError? {
            DispatchQueue.main.async {
                self.showError(self.friendlyErrorMessage(for: error))
            }
            return
        }

        DispatchQueue.main.async {
                self.hideError()
                    print("User signed in succesfully")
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
            case .userNotFound, .wrongPassword, .invalidCredential:
                return "Incorrect email or password."
            case .invalidEmail:
                return "Please enter a valid email address."
            case .userDisabled:
                return "This account has been disabled."
            case .tooManyRequests:
                return "Too many failed attempts. Please try again later."
            case .networkError:
                return "Network error. Please check your internet connection."
            default:
            return error.localizedDescription
        }
    }

    func navigateToHome() {
        performSegue(withIdentifier: "NavigateToHome", sender: nil)
    }
}
