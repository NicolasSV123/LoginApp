//
//  TaskListViewController.swift
//  LoginApp
//
//  Created by Mananas on 09/12/2026.
//

import UIKit
import FirebaseFirestore
import FirebaseAuth

class TaskListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    var toDoList: [ToDo] = []
    
    var listener: ListenerRegistration? = nil
    
    @IBOutlet weak var tableView: UITableView!

    override func viewDidLoad() {
            super.viewDidLoad()

            // Do any additional setup after loading the view.
            tableView.dataSource = self
            tableView.delegate = self
        }
        
        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            
            fetchData()
        }
        
        override func viewDidDisappear(_ animated: Bool) {
            super.viewDidDisappear(animated)
            
            listener?.remove()
            listener = nil
        }
        

        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            return toDoList.count
        }
        
        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
            let cell = tableView.dequeueReusableCell(withIdentifier: "Task Cell", for: indexPath) as! TaskViewCell
            let item = toDoList[indexPath.row]
            cell.configure(with: item)
            return cell
        }
        
        func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
            let item = toDoList[indexPath.row]
            checkTask(task: item)
            tableView.deselectRow(at: indexPath, animated: true)
        }
        
        func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
            let item = UIContextualAction(style: .destructive, title: "Delete") { [unowned self] (contextualAction, view, boolValue) in
                let item = self.toDoList[indexPath.row]
                self.deleteTask(task: item)
            }
            item.image = UIImage(systemName: "trash.fill")

            let swipeActions = UISwipeActionsConfiguration(actions: [item])
        
            return swipeActions
        }
        
        @IBAction func addTaskMenuClicked(_ sender: Any) {
            let alertController = UIAlertController(title: "New Task", message: "What should be done?", preferredStyle: .alert)
            
            alertController.addTextField()

            let submitAction = UIAlertAction(title: "Create", style: .default) { [unowned alertController, unowned self] _ in
                let taskTitle = alertController.textFields![0].text ?? ""
                // Save the task
                self.createTask(title: taskTitle)
            }

            alertController.addAction(submitAction)

            present(alertController, animated: true)
        }
        
        func createTask(title: String) {
            let db = Firestore.firestore()
            let userId = Auth.auth().currentUser!.uid
            do {
                let docRef = db.collection("ToDos").document()
                
                let task = ToDo(id: docRef.documentID, title: title, done: false, userId: userId)
                try docRef.setData(from: task)
            } catch let error {
                print("Error writing to do to Firestore: \(error)")
            }
        }
        
        func checkTask(task: ToDo) {
            let db = Firestore.firestore()
            
            var task = task
            task.done = !task.done
            
            do {
                try db.collection("ToDos").document(task.id).setData(from: task)
                print("Document successfully written!")
            } catch {
                print("Error writing document: \(error)")
            }
        }
        
        func deleteTask(task: ToDo) {
            let db = Firestore.firestore()
            
            Task {
                do {
                    try await db.collection("ToDos").document(task.id).delete()
                    print("Document successfully removed!")
                } catch {
                    print("Error removing document: \(error)")
                }
            }
        }

        func fetchData() {
            let db = Firestore.firestore()
            let userId = Auth.auth().currentUser!.uid
            
            let snapshotListener = db.collection("ToDos").whereField("userId", isEqualTo: userId).addSnapshotListener { querySnapshot, error in
                guard let documents = querySnapshot?.documents else {
                    print("Error fetching documents: \(error!)")
                    return
                }
                
                var items: [ToDo] = []
                
                do {
                    for document in documents {
                        let item = try document.data(as: ToDo.self)
                        items.append(item)
                        print("\(document.documentID) => \(document.data())")
                    }
                } catch {
                    print("Error getting documents: \(error)")
                }
                
                self.toDoList = items
                self.tableView.reloadData()
            }
            
            listener = snapshotListener
        }
    }
