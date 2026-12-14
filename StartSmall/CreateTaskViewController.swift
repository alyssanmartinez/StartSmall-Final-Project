//  CreateTaskViewController.swift
//  StartSmall

import UIKit

class CreateTaskViewController: UIViewController {

    //Inout controls for the task name, difficulty, and manual steps
    let taskField = UITextField()
    let struggleField = UITextField()
    let stepsView = UITextView()

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Create Task"
        view.backgroundColor = .systemBackground

        //COnfigure the labels and input fields for the task entry form
        let taskLabel = UILabel()
        taskLabel.text = "What do you want to accomplish?"
        taskLabel.numberOfLines = 0
        taskLabel.font = .systemFont(ofSize: 20, weight: .semibold)

        taskField.placeholder = "Example: Finish homework"
        taskField.borderStyle = .roundedRect

        let struggleLabel = UILabel()
        struggleLabel.text = "What makes it difficult to start?"
        struggleLabel.numberOfLines = 0

        struggleField.placeholder = "Optional"
        struggleField.borderStyle = .roundedRect

        let stepsLabel = UILabel()
        stepsLabel.text = "Your small steps (one per line)"
        stepsLabel.numberOfLines = 0

        stepsView.font = .systemFont(ofSize: 17)
        stepsView.backgroundColor = .secondarySystemBackground
        stepsView.layer.cornerRadius = 10
        stepsView.heightAnchor.constraint(equalToConstant: 140).isActive = true

        //Provide an entry point for the planned AI breakdown feature
        let aiButton = UIButton(type: .system)
        aiButton.setTitle("Help me break it down with AI", for: .normal)
        aiButton.addTarget(
            self,
            action: #selector(showAIMessage),
            for: .touchUpInside
        )

        //Configure the button that previews the task entry
        let saveButton = UIButton(type: .system)
        saveButton.setTitle("Save Task", for: .normal)
        saveButton.backgroundColor = .systemIndigo
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.layer.cornerRadius = 12
        saveButton.heightAnchor.constraint(equalToConstant: 52).isActive = true
        saveButton.addTarget(
            self,
            action: #selector(saveTask),
            for: .touchUpInside
        )

        //Arrange the form controls in a vertical stack
        let stackView = UIStackView(arrangedSubviews: [
            taskLabel,
            taskField,
            struggleLabel,
            struggleField,
            stepsLabel,
            stepsView,
            aiButton,
            saveButton
        ])
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false

        //Allow the form to scroll when space is limited or the keyboard is open
        let scrollView = UIScrollView()
        scrollView.keyboardDismissMode = .onDrag
        scrollView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        scrollView.addSubview(stackView)

        //Size the scrollable form and keep it above the keyboard
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor
            ),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(
                equalTo: view.keyboardLayoutGuide.topAnchor
            ),

            stackView.topAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.topAnchor,
                constant: 24
            ),
            stackView.leadingAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.leadingAnchor,
                constant: 24
            ),
            stackView.trailingAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.trailingAnchor,
                constant: -24
            ),
            stackView.bottomAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.bottomAnchor,
                constant: -24
            ),
            stackView.widthAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.widthAnchor,
                constant: -48
            )
        ])
    }

    //Explain that AI assistance is planned for the future
    @objc func showAIMessage() {
        showMessage(
            title: "AI Breakdown",
            message: "AI assistance is planned for a later milestone. You can enter your own steps above."
        )
    }

    //Check for a task name and show a preview without saving the data yet
    @objc func saveTask() {
        view.endEditing(true)

        let name = taskField.text?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        guard !name.isEmpty else {
            showMessage(
                title: "Add a task name",
                message: "Enter something you want to accomplish."
            )
            return
        }

        showMessage(
            title: "Task Preview",
            message: "Your task is called \"\(name)\". Saving tasks will be added in a later milestone."
        )
    }

    //Reuse the same alert setup for form feedback
    func showMessage(title: String, message: String) {
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
