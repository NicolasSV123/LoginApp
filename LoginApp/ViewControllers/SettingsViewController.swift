//
//  SettingsViewController.swift
//  LoginApp
//
//  Created by Mananas on 03/12/2026.
//


import UIKit
import FirebaseAuth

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
}
