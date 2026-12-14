// Start Small - CPSC 411 Milestone 2

import SwiftUI
import Combine
import UserNotifications

// MARK: - The data I use for tasks

// Each small step has a name and a Boolean to tell me if it is finished.
struct SmallStep: Identifiable, Codable {
    var id = UUID()
    var title: String
    var isComplete = false
}

// A task has a title, an optional note, and an array of smaller steps.
struct SmallTask: Identifiable, Codable {
    var id = UUID()
    var title: String
    var note = ""
    var steps: [SmallStep]

    // I count completed steps with a regular loop so the progress is easy to follow.
    var completedSteps: Int {
        var count = 0
        for step in steps {
            if step.isComplete {
                count += 1
            }
        }
        return count
    }

    var progress: Double {
        if steps.isEmpty { return 0 }
        return Double(completedSteps) / Double(steps.count)
    }

    var nextStep: SmallStep? {
        for step in steps {
            if !step.isComplete {
                return step
            }
        }
        return nil
    }
}

// MARK: - Gentle reminders

// These are local iPhone notifications, I only schedule them when the user turns reminders on and has unfinished steps.
struct StartSmallReminders {
    static let enabledKey = "StartSmall.Reminders.Enabled"
    static let hourKey = "StartSmall.Reminders.Hour"
    static let dailyID = "StartSmall.DailyReminder"
    static let testID = "StartSmall.TestReminder"

    static func hasUnfinishedSteps(tasks: [SmallTask]) -> Bool {
        for task in tasks {
            if task.nextStep != nil {
                return true
            }
        }
        return false
    }

    static func updateDailyReminder(tasks: [SmallTask]) {
        let center = UNUserNotificationCenter.current()

        // I remove the old reminder first so I don't create duplicates.
        center.removePendingNotificationRequests(withIdentifiers: [dailyID])

        let enabled = UserDefaults.standard.bool(forKey: enabledKey)
        if !enabled || !hasUnfinishedSteps(tasks: tasks) {
            return
        }

        let savedHour = UserDefaults.standard.object(forKey: hourKey) as? Int
        let hour = savedHour ?? 18 // 6 PM if the user hasn't chosen a time yet.

        let content = UNMutableNotificationContent()
        content.title = "Start Small"
        content.body = "You don't have to do everything. Try just one small step today."
        content.sound = .default

        var date = DateComponents()
        date.hour = hour
        date.minute = 0

        // One gentle reminder each day, not a separate alert for every task.
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
        let request = UNNotificationRequest(identifier: dailyID, content: content, trigger: trigger)

        center.add(request) { error in
            if let error = error {
                print("Could not schedule reminder: \(error)")
            }
        }
    }

    static func turnOffReminders() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [dailyID, testID])
    }

    static func sendTestReminder() {
        // The test is one notification after 10 seconds, just to check it works.
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [testID])

        let content = UNMutableNotificationContent()
        content.title = "Start Small - Test"
        content.body = "One small step is enough to get started!"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false)
        let request = UNNotificationRequest(identifier: testID, content: content, trigger: trigger)
        center.add(request) { error in
            if let error = error {
                print("Could not schedule test notification: \(error)")
            }
        }
    }
}

// MARK: - Keep the tasks in one place

// @Published tells SwiftUI when the tasks change, so the screens can update.
// UserDefaults was covered as a way to keep a small amount of local data.
class StartSmallTaskStore: ObservableObject {
    // I kept the same key as my last version so I don't lose saved tasks.
    private let storageKey = "StartSmall.SwiftUI.Tasks.v1"

    @Published var tasks: [SmallTask] = [] {
        didSet {
            saveTasks()
            // If the user finishes everything, I stop sending daily reminders.
            StartSmallReminders.updateDailyReminder(tasks: tasks)
        }
    }

    init() {
        if let savedData = UserDefaults.standard.data(forKey: storageKey),
           let savedTasks = try? JSONDecoder().decode([SmallTask].self, from: savedData) {
            tasks = savedTasks
        } else {
            // These sample tasks help me show the screens on a fresh install. Can be deleted
            tasks = [
                SmallTask(
                    title: "Finish CPSC 411 assignment",
                    note: "Start with one small, manageable step.",
                    steps: [
                        SmallStep(title: "Open the assignment instructions"),
                        SmallStep(title: "Read the first requirement"),
                        SmallStep(title: "Create a short checklist"),
                        SmallStep(title: "Work for five minutes")
                    ]
                ),
                SmallTask(
                    title: "Clean my room",
                    note: "A little at a time is enough.",
                    steps: [
                        SmallStep(title: "Pick up five pieces of clothing"),
                        SmallStep(title: "Throw away any visible trash"),
                        SmallStep(title: "Clear one section of the desk"),
                        SmallStep(title: "Make the bed")
                    ]
                )
            ]
        }

        // Check the saved reminder setting when the app opens again.
        StartSmallReminders.updateDailyReminder(tasks: tasks)
    }

    func saveTasks() {
        // This saves the array, so my changes stay there after I reopen the app.
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    func task(withID id: UUID) -> SmallTask? {
        for item in tasks {
            if item.id == id {
                return item
            }
        }
        return nil
    }

    func addTask(title: String, note: String, stepTitles: [String]) {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanTitle.isEmpty { return }

        var newSteps: [SmallStep] = []
        for stepTitle in stepTitles {
            let text = stepTitle.trimmingCharacters(in: .whitespacesAndNewlines)
            if !text.isEmpty {
                newSteps.append(SmallStep(title: text))
            }
        }

        if newSteps.isEmpty {
            newSteps.append(SmallStep(title: "Spend two minutes getting started"))
        }

        let newTask = SmallTask(
            title: cleanTitle,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            steps: newSteps
        )
        tasks.insert(newTask, at: 0)
    }

    func toggleStep(taskID: UUID, stepID: UUID) {
        // I look for the correct task, then the correct step.
        for taskIndex in tasks.indices {
            if tasks[taskIndex].id == taskID {
                for stepIndex in tasks[taskIndex].steps.indices {
                    if tasks[taskIndex].steps[stepIndex].id == stepID {
                        tasks[taskIndex].steps[stepIndex].isComplete.toggle()
                        return
                    }
                }
            }
        }
    }

    func updateTask(taskID: UUID, title: String, note: String, steps: [SmallStep]) {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanTitle.isEmpty { return }

        var cleanSteps: [SmallStep] = []
        for step in steps {
            let cleanText = step.title.trimmingCharacters(in: .whitespacesAndNewlines)
            if !cleanText.isEmpty {
                // Keep the existing ID and completion status when editing a step.
                var savedStep = step
                savedStep.title = cleanText
                cleanSteps.append(savedStep)
            }
        }

        // A task should still have at least one step after editing.
        if cleanSteps.isEmpty { return }

        for index in tasks.indices {
            if tasks[index].id == taskID {
                var editedTask = tasks[index]
                editedTask.title = cleanTitle
                editedTask.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
                editedTask.steps = cleanSteps
                tasks[index] = editedTask
                return
            }
        }
    }

    func deleteTasks(ids: [UUID]) {
        // I only keep tasks that were not selected for deletion.
        var remainingTasks: [SmallTask] = []
        for item in tasks {
            if !ids.contains(item.id) {
                remainingTasks.append(item)
            }
        }
        tasks = remainingTasks
    }
}

// MARK: - Colors shared between screens

// Keeping the colors here helps all my screens look like the same app.
struct SmallColors {
    static let background = Color(red: 0.969, green: 0.967, blue: 0.949)
    static let green = Color(red: 0.09, green: 0.34, blue: 0.25)
    static let lightGreen = Color(red: 0.88, green: 0.94, blue: 0.88)
    static let text = Color(red: 0.16, green: 0.20, blue: 0.17)
}

// MARK: - Starting screen

struct StartSmallRootView: View {
    // One copy of the store is shared with the other screens.
    @StateObject private var store = StartSmallTaskStore()

    var body: some View {
        NavigationView {
            StartSmallHomeScreen(store: store)
        }
        .navigationViewStyle(.stack)
        .tint(SmallColors.green)
    }
}

// MARK: - Home screen

struct StartSmallHomeScreen: View {
    @ObservedObject var store: StartSmallTaskStore

    var totalSteps: Int {
        var count = 0
        for task in store.tasks {
            count += task.steps.count
        }
        return count
    }

    var finishedSteps: Int {
        var count = 0
        for task in store.tasks {
            count += task.completedSteps
        }
        return count
    }

    var nextTask: SmallTask? {
        for task in store.tasks {
            if task.nextStep != nil { return task }
        }
        return nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Hi there!")
                    .font(.subheadline)
                    .foregroundColor(.gray)

                Text("Let's start small.")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(SmallColors.text)

                Text("You don't have to do everything. Just one small step.")
                    .foregroundColor(.gray)

                // Show the first unfinished step so the user knows where to start.
                VStack(alignment: .leading, spacing: 12) {
                    Label("Your next step", systemImage: "leaf")
                        .font(.headline)
                        .foregroundColor(SmallColors.green)

                    if let task = nextTask, let step = task.nextStep {
                        Text(step.title)
                            .font(.title3)
                            .bold()
                        Text(task.title)
                            .foregroundColor(.gray)

                        NavigationLink(destination: StartSmallFocusScreen(store: store, taskID: task.id)) {
                            Text("Start Now")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(15)
                                .foregroundColor(.white)
                                .background(SmallColors.green)
                                .cornerRadius(15)
                        }
                    } else {
                        Text("All caught up! Add a task when you're ready.")
                            .foregroundColor(.gray)
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .cornerRadius(20)

                VStack(alignment: .leading, spacing: 9) {
                    HStack {
                        Text("Overall Progress").font(.headline)
                        Spacer()
                        Text("\(finishedSteps)/\(totalSteps) steps")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    ProgressView(value: Double(finishedSteps), total: Double(max(1, totalSteps)))
                        .tint(SmallColors.green)
                }
                .padding(18)
                .background(Color.white)
                .cornerRadius(20)

                NavigationLink(destination: StartSmallTaskListScreen(store: store)) {
                    Label("My Tasks", systemImage: "checklist")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .foregroundColor(.white)
                        .background(SmallColors.green)
                        .cornerRadius(15)
                }

                NavigationLink(destination: StartSmallCreateTaskScreen(store: store)) {
                    Label("Create a Task", systemImage: "plus.circle")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .foregroundColor(SmallColors.green)
                        .background(SmallColors.lightGreen)
                        .cornerRadius(15)
                }

                // Reminders are optional, since the goal is to feel less overwhelmed.
                NavigationLink(destination: StartSmallReminderScreen(store: store)) {
                    Label("Gentle Reminders", systemImage: "bell")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .foregroundColor(SmallColors.green)
                        .background(Color.white)
                        .cornerRadius(15)
                }
            }
            .padding(18)
        }
        .background(SmallColors.background)
        .navigationTitle("Start Small")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - My Tasks screen

struct StartSmallTaskListScreen: View {
    @ObservedObject var store: StartSmallTaskStore

    // @State is useful here because the buttons change what the screen shows.
    @State private var isSelecting = false
    @State private var selectedIDs: [UUID] = []
    @State private var pendingIDs: [UUID] = []
    @State private var showDeleteAlert = false

    func selectTask(id: UUID) {
        // Tapping the same task twice removes it from the selection.
        if let index = selectedIDs.firstIndex(of: id) {
            selectedIDs.remove(at: index)
        } else {
            selectedIDs.append(id)
        }
    }

    func selectAll() {
        if selectedIDs.count == store.tasks.count {
            selectedIDs.removeAll()
        } else {
            selectedIDs.removeAll()
            for task in store.tasks {
                selectedIDs.append(task.id)
            }
        }
    }

    func selectCompleted() {
        // This is helpful when I want to clear finished tasks all at once.
        for task in store.tasks {
            if !task.steps.isEmpty && task.completedSteps == task.steps.count {
                if !selectedIDs.contains(task.id) {
                    selectedIDs.append(task.id)
                }
            }
        }
    }

    func askToDelete(ids: [UUID]) {
        if ids.isEmpty { return }
        pendingIDs = ids
        showDeleteAlert = true
    }

    func swipeToDelete(at offsets: IndexSet) {
        // Swipe-to-delete works too, but I still ask before deleting anything.
        if isSelecting { return }
        var ids: [UUID] = []
        for index in offsets {
            if store.tasks.indices.contains(index) {
                ids.append(store.tasks[index].id)
            }
        }
        askToDelete(ids: ids)
    }

    var body: some View {
        VStack(spacing: 0) {
            List {
                if store.tasks.isEmpty {
                    Text("Your list is clear! Add a task whenever you're ready.")
                        .foregroundColor(.gray)
                }

                ForEach(store.tasks) { task in
                    if isSelecting {
                        Button {
                            selectTask(id: task.id)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: selectedIDs.contains(task.id) ? "checkmark.circle.fill" : "circle")
                                    .font(.title2)
                                    .foregroundColor(SmallColors.green)
                                taskRow(task: task)
                            }
                        }
                        .buttonStyle(.plain)
                    } else {
                        NavigationLink(destination: StartSmallTaskDetailScreen(store: store, taskID: task.id)) {
                            taskRow(task: task)
                        }
                    }
                }
                .onDelete(perform: swipeToDelete)
            }
            .scrollContentBackground(.hidden)

            if isSelecting && !store.tasks.isEmpty {
                // These controls only show while the user is choosing tasks.
                VStack(spacing: 12) {
                    HStack {
                        Button("Select Completed") { selectCompleted() }
                        Spacer()
                        Button(selectedIDs.count == store.tasks.count ? "Clear Selection" : "Select All") {
                            selectAll()
                        }
                    }
                    .font(.subheadline)
                    .foregroundColor(SmallColors.green)

                    Button {
                        askToDelete(ids: selectedIDs)
                    } label: {
                        Text("Delete Selected (\(selectedIDs.count))")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(14)
                            .background(selectedIDs.isEmpty ? Color.gray : Color.red)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .disabled(selectedIDs.isEmpty)
                }
                .padding(15)
                .background(Color.white)
            }
        }
        .background(SmallColors.background)
        .navigationTitle("My Tasks")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack {
                    if !isSelecting {
                        NavigationLink(destination: StartSmallCreateTaskScreen(store: store)) {
                            Image(systemName: "plus")
                        }
                    }
                    if !store.tasks.isEmpty {
                        Button(isSelecting ? "Done" : "Select") {
                            isSelecting.toggle()
                            selectedIDs.removeAll()
                        }
                    }
                }
            }
        }
        .alert("Delete selected tasks?", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {
                pendingIDs.removeAll()
            }
            Button("Delete", role: .destructive) {
                // After deleting, the store saves the new list automatically.
                store.deleteTasks(ids: pendingIDs)
                pendingIDs.removeAll()
                selectedIDs.removeAll()
                isSelecting = false
            }
        } message: {
            Text("This will permanently remove \(pendingIDs.count) task(s) and their steps.")
        }
    }

    // I reuse this small layout for every task in the list.
    func taskRow(task: SmallTask) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(task.title).font(.headline)
            Text("\(task.completedSteps) of \(task.steps.count) steps complete")
                .font(.caption)
                .foregroundColor(.gray)
            ProgressView(value: task.progress)
                .tint(SmallColors.green)
        }
        .padding(.vertical, 5)
    }
}

// MARK: - Task Details screen

struct StartSmallTaskDetailScreen: View {
    @ObservedObject var store: StartSmallTaskStore
    let taskID: UUID

    var body: some View {
        ScrollView {
            if let task = store.task(withID: taskID) {
                VStack(alignment: .leading, spacing: 16) {
                    Text(task.title).font(.title).bold()
                    if !task.note.isEmpty {
                        Text(task.note).foregroundColor(.gray)
                    }

                    VStack(alignment: .leading, spacing: 9) {
                        Text("\(task.completedSteps) of \(task.steps.count) completed")
                            .font(.headline)
                        ProgressView(value: task.progress)
                            .tint(SmallColors.green)
                    }
                    .padding(18)
                    .background(Color.white)
                    .cornerRadius(20)

                    NavigationLink(destination: StartSmallEditTaskScreen(store: store, taskID: taskID)) {
                        Label("Edit Task & Steps", systemImage: "pencil")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(14)
                            .foregroundColor(SmallColors.green)
                            .background(SmallColors.lightGreen)
                            .cornerRadius(14)
                    }

                    Text("Small steps").font(.title3).bold()

                    ForEach(task.steps) { step in
                        Button {
                            store.toggleStep(taskID: taskID, stepID: step.id)
                        } label: {
                            HStack(alignment: .top, spacing: 13) {
                                Image(systemName: step.isComplete ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundColor(SmallColors.green)
                                Text(step.title)
                                    .foregroundColor(SmallColors.text)
                                    .strikethrough(step.isComplete)
                                Spacer()
                            }
                        }
                        .padding(15)
                        .background(Color.white)
                        .cornerRadius(14)
                    }

                    if task.nextStep != nil {
                        NavigationLink(destination: StartSmallFocusScreen(store: store, taskID: taskID)) {
                            Text("Start Next Step")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(15)
                                .foregroundColor(.white)
                                .background(SmallColors.green)
                                .cornerRadius(15)
                        }
                    } else {
                        Text("Task complete! You did it one step at a time.")
                            .font(.headline)
                            .foregroundColor(SmallColors.green)
                    }
                }
                .padding(18)
            } else {
                Text("This task is no longer available.")
            }
        }
        .background(SmallColors.background)
        .navigationTitle("Task Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Create Task screen

struct DraftStep: Identifiable {
    let id = UUID()
    var title: String
}

struct StartSmallCreateTaskScreen: View {
    @ObservedObject var store: StartSmallTaskStore
    @Environment(\.dismiss) private var dismiss
    @State private var taskTitle = ""
    @State private var taskNote = ""
    @State private var draftSteps: [DraftStep] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Add a New Task").font(.title).bold()

                VStack(alignment: .leading, spacing: 10) {
                    Text("What are you trying to start?").font(.headline)
                    TextField("e.g., Clean my room", text: $taskTitle)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(18)
                .background(Color.white)
                .cornerRadius(20)

                VStack(alignment: .leading, spacing: 10) {
                    Text("What's making it difficult? (optional)").font(.headline)
                    TextField("e.g., I'm not sure where to begin", text: $taskNote, axis: .vertical)
                        .lineLimit(2...4)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(18)
                .background(Color.white)
                .cornerRadius(20)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Your small steps").font(.headline)
                    if draftSteps.isEmpty {
                        Text("Start by adding one small step below.")
                            .foregroundColor(.gray)
                    }
                    ForEach($draftSteps) { $step in
                        HStack {
                            TextField("A small step", text: $step.title)
                                .textFieldStyle(.roundedBorder)
                            Button {
                                // Removing a blank or unwanted step should be easy.
                                draftSteps.removeAll { $0.id == step.id }
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                            }
                        }
                    }
                    Button {
                        draftSteps.append(DraftStep(title: ""))
                    } label: {
                        Label("Add a step", systemImage: "plus.circle")
                            .foregroundColor(SmallColors.green)
                    }
                }
                .padding(18)
                .background(Color.white)
                .cornerRadius(20)

                Button {
                    // I create a normal array of strings from the text fields.
                    var names: [String] = []
                    for step in draftSteps {
                        names.append(step.title)
                    }
                    store.addTask(title: taskTitle, note: taskNote, stepTitles: names)
                    dismiss()
                } label: {
                    Text("Save Task")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(15)
                        .foregroundColor(.white)
                        .background(SmallColors.green)
                        .cornerRadius(15)
                }
                .disabled(taskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(18)
        }
        .background(SmallColors.background)
        .navigationTitle("Create Task")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Edit an existing task

// This is almost the same layout as Create Task, but it loads saved values first.
struct StartSmallEditTaskScreen: View {
    @ObservedObject var store: StartSmallTaskStore
    let taskID: UUID
    @Environment(\.dismiss) private var dismiss

    @State private var taskTitle = ""
    @State private var taskNote = ""
    @State private var editedSteps: [SmallStep] = []
    @State private var hasLoaded = false

    func loadTask() {
        if hasLoaded { return }
        if let task = store.task(withID: taskID) {
            taskTitle = task.title
            taskNote = task.note
            editedSteps = task.steps
            hasLoaded = true
        }
    }

    func removeStep(id: UUID) {
        // A simple loop finds the exact step the user wants to remove.
        for index in editedSteps.indices {
            if editedSteps[index].id == id {
                editedSteps.remove(at: index)
                return
            }
        }
    }

    var canSave: Bool {
        if taskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return false
        }
        for step in editedSteps {
            if !step.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return true
            }
        }
        return false
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Edit Your Task").font(.title).bold()

                VStack(alignment: .leading, spacing: 10) {
                    Text("Task name").font(.headline)
                    TextField("Task name", text: $taskTitle)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(18)
                .background(Color.white)
                .cornerRadius(20)

                VStack(alignment: .leading, spacing: 10) {
                    Text("What makes it difficult? (optional)").font(.headline)
                    TextField("Notes", text: $taskNote, axis: .vertical)
                        .lineLimit(2...4)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(18)
                .background(Color.white)
                .cornerRadius(20)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Edit small steps").font(.headline)
                    Text("You can rename, add, or remove steps here. Completed steps stay completed unless you change them in Task Details.")
                        .font(.caption)
                        .foregroundColor(.gray)

                    ForEach($editedSteps) { $step in
                        HStack(spacing: 10) {
                            Image(systemName: step.isComplete ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(SmallColors.green)
                            TextField("Small step", text: $step.title)
                                .textFieldStyle(.roundedBorder)
                            Button {
                                removeStep(id: step.id)
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                            }
                            .accessibilityLabel("Remove step")
                        }
                    }

                    Button {
                        editedSteps.append(SmallStep(title: ""))
                    } label: {
                        Label("Add a Step", systemImage: "plus.circle")
                            .foregroundColor(SmallColors.green)
                    }
                }
                .padding(18)
                .background(Color.white)
                .cornerRadius(20)

                Button {
                    // Saving also refreshes My Tasks and the progress on Home.
                    store.updateTask(taskID: taskID, title: taskTitle, note: taskNote, steps: editedSteps)
                    dismiss()
                } label: {
                    Text("Save Changes")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(15)
                        .foregroundColor(.white)
                        .background(canSave ? SmallColors.green : Color.gray)
                        .cornerRadius(15)
                }
                .disabled(!canSave)

                if !canSave {
                    Text("Add a task name and at least one step to save.")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .padding(18)
        }
        .background(SmallColors.background)
        .navigationTitle("Edit Task")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { loadTask() }
    }
}

// MARK: - Daily reminders

// The user can choose to get one daily notification at a comfortable time.
// This is the standard iOS notification feature and works without internet.
struct StartSmallReminderScreen: View {
    @ObservedObject var store: StartSmallTaskStore

    @State private var remindersOn = UserDefaults.standard.bool(forKey: StartSmallReminders.enabledKey)
    @State private var selectedHour = (UserDefaults.standard.object(forKey: StartSmallReminders.hourKey) as? Int) ?? 18
    @State private var showReminderAlert = false
    @State private var alertMessage = ""

    func changeReminders(isOn: Bool) {
        if isOn {
            // I ask for permission only after the user chooses to turn reminders on.
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { allowed, error in
                DispatchQueue.main.async {
                    if allowed {
                        UserDefaults.standard.set(true, forKey: StartSmallReminders.enabledKey)
                        UserDefaults.standard.set(selectedHour, forKey: StartSmallReminders.hourKey)
                        StartSmallReminders.updateDailyReminder(tasks: store.tasks)
                    } else {
                        remindersOn = false
                        UserDefaults.standard.set(false, forKey: StartSmallReminders.enabledKey)
                        alertMessage = "Allow notifications for Start Small in the iPhone's Settings if you want reminders."
                        showReminderAlert = true
                    }
                }
            }
        } else {
            UserDefaults.standard.set(false, forKey: StartSmallReminders.enabledKey)
            StartSmallReminders.turnOffReminders()
        }
    }

    func changeTime(hour: Int) {
        UserDefaults.standard.set(hour, forKey: StartSmallReminders.hourKey)
        if remindersOn {
            StartSmallReminders.updateDailyReminder(tasks: store.tasks)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Gentle Reminders").font(.title).bold()
                Text("A little reminder can help, but you can always turn it off.")
                    .foregroundColor(.gray)

                VStack(alignment: .leading, spacing: 15) {
                    Toggle("Daily reminder", isOn: $remindersOn)
                        .tint(SmallColors.green)
                        .onChange(of: remindersOn) { oldValue, newValue in
                            changeReminders(isOn: newValue)
                        }

                    HStack {
                        Text("Reminder time")
                        Spacer()
                        Picker("Reminder time", selection: $selectedHour) {
                            Text("9:00 AM").tag(9)
                            Text("12:00 PM").tag(12)
                            Text("3:00 PM").tag(15)
                            Text("6:00 PM").tag(18)
                            Text("8:00 PM").tag(20)
                        }
                        .pickerStyle(.menu)
                        .onChange(of: selectedHour) { oldHour, newHour in
                            changeTime(hour: newHour)
                        }
                    }

                    if remindersOn {
                        if StartSmallReminders.hasUnfinishedSteps(tasks: store.tasks) {
                            Text("You'll get one reminder each day at the selected time.")
                                .font(.subheadline)
                                .foregroundColor(SmallColors.green)
                        } else {
                            Text("You have no unfinished steps, so no daily reminder is scheduled right now.")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }

                        Button("Try a Test Notification (10 sec)") {
                            StartSmallReminders.sendTestReminder()
                            alertMessage = "The test will appear in about 10 seconds. Put the app in the background to see the banner."
                            showReminderAlert = true
                        }
                        .foregroundColor(SmallColors.green)
                    }
                }
                .padding(18)
                .background(Color.white)
                .cornerRadius(20)

                Text("To see the test notification, go to the Simulator Home Screen after pressing the test button. Notifications may not show a banner while the app is open.")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(18)
        }
        .background(SmallColors.background)
        .navigationTitle("Reminders")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Gentle Reminders", isPresented: $showReminderAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }
}

// MARK: - Focus timer

// The basic timer is the same idea as the version I already tested.
// I kept the choices flexible because five minutes is not always enough.
// Timer.publish and onReceive are SwiftUI/Combine helpers for the countdown.
struct StartSmallFocusScreen: View {
    @ObservedObject var store: StartSmallTaskStore
    let taskID: UUID

    let focusOptions = [1, 5, 10, 15, 25, 30, 45, 60]
    @State private var selectedMinutes = 5
    @State private var secondsRemaining = 5 * 60
    @State private var isRunning = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var timerText: String {
        let minutes = secondsRemaining / 60
        let seconds = secondsRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    func resetTimer() {
        isRunning = false
        secondsRemaining = selectedMinutes * 60
    }

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "leaf.fill")
                .font(.system(size: 56))
                .foregroundColor(SmallColors.green)
                .frame(width: 120, height: 120)
                .background(SmallColors.lightGreen)
                .clipShape(Circle())

            if let task = store.task(withID: taskID), let step = task.nextStep {
                Text("Focus on one small step")
                    .font(.headline)
                    .foregroundColor(.gray)
                Text(step.title)
                    .font(.title2)
                    .bold()
                    .multilineTextAlignment(.center)
                    .foregroundColor(SmallColors.text)

                HStack {
                    Text("Focus length")
                    Spacer()
                    Picker("Focus length", selection: $selectedMinutes) {
                        ForEach(focusOptions, id: \.self) { minutes in
                            Text("\(minutes) minutes").tag(minutes)
                        }
                    }
                    .pickerStyle(.menu)
                }
                .padding(14)
                .background(Color.white)
                .cornerRadius(14)

                Text(timerText)
                    .font(.system(size: 58, weight: .semibold, design: .rounded))
                    .monospacedDigit()

                Button(isRunning ? "Pause Timer" : "Start Focus") {
                    if secondsRemaining == 0 {
                        secondsRemaining = selectedMinutes * 60
                    }
                    isRunning.toggle()
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(15)
                .foregroundColor(.white)
                .background(SmallColors.green)
                .cornerRadius(15)

                Button("Reset Timer") {
                    resetTimer()
                }
                .foregroundColor(SmallColors.green)

                Button("Mark Step Complete") {
                    store.toggleStep(taskID: taskID, stepID: step.id)
                    resetTimer()
                }
                .font(.headline)
                .foregroundColor(SmallColors.green)
            } else {
                Text("All steps complete!")
                    .font(.title2)
                    .bold()
            }
            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SmallColors.background)
        .navigationTitle("Focus Time")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: selectedMinutes) {
            resetTimer()
        }
        .onReceive(timer) { _ in
            if isRunning {
                if secondsRemaining > 0 {
                    secondsRemaining -= 1
                }
                if secondsRemaining == 0 {
                    isRunning = false
                }
            }
        }
        .onDisappear {
            isRunning = false
        }
    }
}

// Xcode can show a preview, but my app actually launches through SceneDelegate.
struct StartSmallRootView_Previews: PreviewProvider {
    static var previews: some View {
        StartSmallRootView()
    }
}
