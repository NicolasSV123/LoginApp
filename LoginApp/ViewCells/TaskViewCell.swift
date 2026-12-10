//
//  TaskViewCell.swift
//  LoginApp
//
//  Created by Mananas on 09/12/2026.
//

import UIKit

class TaskViewCell: UITableViewCell {
    
    @IBOutlet weak var titleLabe: UILabel!
    @IBOutlet weak var checkImageView: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
    func configure(with task: ToDo) {
        titleLabe.text = task.title
        checkImageView.image = if task.done {
            UIImage(systemName: "checkmark.circle.fill")
        } else {
            UIImage(systemName: "circle")
        }
    }
}
