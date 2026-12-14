//  TaskDetailViewController.swift
//  StartSmall

import UIKit

class TaskDetailViewController: UIViewController {

    //Receive the task name and steps from the task list
    var taskName = ""
    var steps: [String] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Task Details"
        view.backgroundColor = .systemBackground

        //Display the selected task's name
        let taskLabel = UILabel()
        taskLabel.text = taskName
        taskLabel.font = .systemFont(ofSize: 28, weight: .bold)
        taskLabel.numberOfLines = 0

        let headingLabel = UILabel()
        headingLabel.text = "Your small steps"
        headingLabel.font = .systemFont(ofSize: 20, weight: .semibold)

        //Organize the task information and controls vertically
        let stackView = UIStackView(arrangedSubviews: [
            taskLabel,
            headingLabel
        ])
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.setCustomSpacing(28, after: taskLabel)
        stackView.translatesAutoresizingMaskIntoConstraints = false

        // Give each step a label and a temporary completion switch
        for step in steps {
            let stepLabel = UILabel()
            stepLabel.text = step
            stepLabel.font = .systemFont(ofSize: 17)
            stepLabel.numberOfLines = 0

            let completionSwitch = UISwitch()
            completionSwitch.onTintColor = .systemIndigo

            let row = UIStackView(arrangedSubviews: [
                stepLabel,
                completionSwitch
            ])
            row.axis = .horizontal
            row.spacing = 12
            row.alignment = .center

            stackView.addArrangedSubview(row)
        }
        
        //Create the focus section with duration choices and a start button
        let focusLabel = UILabel()
        focusLabel.text = "Focus on one small step"
        focusLabel.font = .systemFont(ofSize: 20, weight: .semibold)

        let durationControl = UISegmentedControl(items: [
            "5 min", "10 min", "15 min"
        ])
        durationControl.selectedSegmentIndex = 0

        let focusButton = UIButton(type: .system)
        focusButton.setTitle("Start Focus", for: .normal)
        focusButton.titleLabel?.font = .systemFont(
            ofSize: 18,
            weight: .semibold
        )
        focusButton.backgroundColor = .systemIndigo
        focusButton.setTitleColor(.white, for: .normal)
        focusButton.layer.cornerRadius = 12
        focusButton.heightAnchor.constraint(equalToConstant: 52).isActive = true
        focusButton.addTarget(
            self,
            action: #selector(startFocus),
            for: .touchUpInside
        )

        if let lastStep = stackView.arrangedSubviews.last {
            stackView.setCustomSpacing(32, after: lastStep)
        }

        stackView.addArrangedSubview(focusLabel)
        stackView.addArrangedSubview(durationControl)
        stackView.addArrangedSubview(focusButton)
        
        view.addSubview(stackView)

        //Align the content with the screen's safe area
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: 24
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
    
    //Show a placeholder message until the countdown timer is implemented
    @objc func startFocus() {
        let alert = UIAlertController(
            title: "Focus Timer",
            message: "Focus timer will be available in a later milestone.",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
