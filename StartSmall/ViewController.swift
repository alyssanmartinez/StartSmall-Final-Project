//  ViewController.swift
//  StartSmall

import UIKit

// Home screen with options to view tasks or create a new task.
class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemBackground
        
        //Create the APP title and subtitle
        let titleLabel = UILabel()
        titleLabel.text = "Start Small"
        titleLabel.font = .systemFont(ofSize: 32, weight: .bold)

        let subtitleLabel = UILabel()
        subtitleLabel.text = "One small step at a time."
        subtitleLabel.font = .systemFont(ofSize: 18)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 0
        
        //Configure the button that opens the task entry form
        let tasksButton = UIButton(type: .system)
        tasksButton.setTitle("My Tasks", for: .normal)
        tasksButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        tasksButton.backgroundColor = .systemIndigo
        tasksButton.setTitleColor(.white, for: .normal)
        tasksButton.layer.cornerRadius = 12
        tasksButton.addTarget(
            self,
            action: #selector(showTasks),
            for: .touchUpInside
        )
        tasksButton.heightAnchor.constraint(equalToConstant: 52).isActive = true

        let createButton = UIButton(type: .system)
        createButton.setTitle("+ Create Task", for: .normal)
        createButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        createButton.backgroundColor = .secondarySystemBackground
        createButton.layer.cornerRadius = 12
        createButton.addTarget(
            self,
            action: #selector(showCreateTask),
            for: .touchUpInside
        )
        createButton.heightAnchor.constraint(equalToConstant: 52).isActive = true
        
        //Arrange the labels and buttons vertically with consistent spacing
        let stackView = UIStackView(arrangedSubviews: [
            titleLabel,
            subtitleLabel,
            tasksButton,
            createButton
        ])
        
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.setCustomSpacing(32, after: subtitleLabel)
        stackView.setCustomSpacing(12, after: tasksButton)
        stackView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stackView)

        //Position the content within the safe area using Auto Layout
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: 32
            ),
            stackView.leadingAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.leadingAnchor,
                constant: 24
            ),
            stackView.trailingAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.trailingAnchor,
                constant: -24
            )
        ])
    }
    
    @objc func showTasks() {
        let taskList = TaskListViewController()
        navigationController?.pushViewController(taskList, animated: true)
    }
    
    //Navigate from Home to the Create Task screen
    @objc func showCreateTask() {
        let createTask = CreateTaskViewController()
        navigationController?.pushViewController(createTask, animated: true)
    }
}
