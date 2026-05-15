import SwiftUI
import SwiftData

struct GoalsAndBillsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var monetization: MonetizationManager
    @EnvironmentObject private var notifications: NotificationManager

    @Query private var goals: [SavingsGoal]
    @Query private var reminders: [BillReminder]

    @State private var goalName = ""
    @State private var goalTarget = ""

    @State private var billName = ""
    @State private var billAmount = ""
    @State private var billDate = Date()
    @State private var repeatsMonthly = true

    var body: some View {
        Form {
            Section("Savings Goal Tracker") {
                TextField("Goal name", text: $goalName)
                TextField("Target amount", text: $goalTarget)
                    .keyboardType(.decimalPad)
                Button("Create Goal") { createGoal() }
                    .disabled(!monetization.isPremiumUnlocked)

                ForEach(goals) { goal in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(goal.name).fontWeight(.semibold)
                        ProgressView(value: goal.progress)
                            .tint(.mint)
                        Text("\(goal.currentAmount, format: .currency(code: "USD")) / \(goal.targetAmount, format: .currency(code: "USD"))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Bill Reminders") {
                TextField("Bill name", text: $billName)
                TextField("Amount", text: $billAmount)
                    .keyboardType(.decimalPad)
                DatePicker("Due date", selection: $billDate, displayedComponents: .date)
                Toggle("Repeat monthly", isOn: $repeatsMonthly)

                Button("Add Reminder") {
                    Task { await createReminder() }
                }
                .disabled(!monetization.isPremiumUnlocked)

                ForEach(reminders) { reminder in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(reminder.name).fontWeight(.semibold)
                            Text(reminder.dueDate, style: .date)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(reminder.amount, format: .currency(code: "USD"))
                    }
                }
                .onDelete(perform: deleteReminders)
            }

            if !monetization.isPremiumUnlocked {
                Text("Premium is required for savings goals and bill reminders.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Goals & Bills")
    }

    private func createGoal() {
        guard monetization.isPremiumUnlocked,
              let target = Double(goalTarget),
              target > 0,
              !goalName.isEmpty else { return }

        modelContext.insert(SavingsGoal(name: goalName, targetAmount: target))
        goalName = ""
        goalTarget = ""
    }

    private func createReminder() async {
        guard monetization.isPremiumUnlocked,
              let amount = Double(billAmount),
              amount > 0,
              !billName.isEmpty else { return }

        await notifications.requestPermissionIfNeeded()
        let reminder = BillReminder(name: billName, amount: amount, dueDate: billDate, repeatsMonthly: repeatsMonthly)
        modelContext.insert(reminder)
        await notifications.schedule(reminder: reminder)

        billName = ""
        billAmount = ""
        billDate = Date()
    }

    private func deleteReminders(at offsets: IndexSet) {
        for index in offsets {
            notifications.removeNotification(id: reminders[index].notificationIdentifier)
            modelContext.delete(reminders[index])
        }
    }
}
