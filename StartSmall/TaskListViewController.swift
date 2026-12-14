//  TaskListViewController.swift
//  StartSmall

import UIKit

class TaskListViewController: UIViewController,
                              UITableViewDataSource,
                              UITableViewDelegate {

    let tableView = UITableView(frame: .zero, style: .insetGrouped)

    //Hard-coded sample tasks for Milestone01
    let tasks = [
        "Finish homework",
        "Clean my room",
        "Start a music project"
    ]

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "My Tasks"
        view.backgroundColor = .systemBackground

        //Connect the table to the methods that provide its data and handle selection
        tableView.dataSource = self
        tableView.delegate = self
        //Register a reusable cell for displaying each task
        tableView.register(
            UITableViewCell.self,
            forCellReuseIdentifier: "TaskCell"
        )

        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        //Make the table fill the available safe area
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor
            ),
            tableView.leadingAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.leadingAnchor
            ),
            tableView.trailingAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.trailingAnchor
            ),
            tableView.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor
            )
        ])
    }

    //Display one row for each sample task
    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        return tasks.count
    }

    //Configure each reusable cell with its task name
    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: "TaskCell",
            for: indexPath
        )

        var content = cell.defaultContentConfiguration()
        content.text = tasks[indexPath.row]
        cell.contentConfiguration = content

        return cell
    }
    
    //Pass the selected task and its simple steps to the detail screen
    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        tableView.deselectRow(at: indexPath, animated: true)

        let detail = TaskDetailViewController()
        detail.taskName = tasks[indexPath.row]

        let sampleSteps = [
            [
                "Open the assignment instructions",
                "Read the first question",
                "Work on just that question"
            ],
            [
                "Pick up five items from the floor",
                "Put dirty clothes in the hamper",
                "Clear one small surface"
            ],
            [
                "Open your music software",
                "Choose a drum sound",
                "Create a short rhythm"
            ]
        ]

        detail.steps = sampleSteps[indexPath.row]
        navigationController?.pushViewController(detail, animated: true)
    }
}
