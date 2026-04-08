import SwiftData
import Foundation

enum PreviewSeeder {
    @MainActor
    static func makeContainer() -> ModelContainer {
        let schema = Schema([
            TransactionEntry.self,
            CategoryBudget.self,
            SavingsGoal.self,
            BillReminder.self,
            AppSettings.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: [config])
        let context = container.mainContext

        context.insert(AppSettings(hasCompletedOnboarding: true, selectedCurrencyCode: "USD"))
        context.insert(CategoryBudget(month: .now, category: .groceries, limitAmount: 600))
        context.insert(CategoryBudget(month: .now, category: .transport, limitAmount: 220))
        context.insert(TransactionEntry(amount: 54.23, category: .groceries, note: "Weekly market", date: .now, type: .expense))
        context.insert(TransactionEntry(amount: 2450, category: .salary, note: "Monthly paycheck", date: .now.addingTimeInterval(-86_400), type: .income))
        context.insert(SavingsGoal(name: "Emergency Fund", targetAmount: 5000, currentAmount: 1250))
        context.insert(BillReminder(name: "Internet", amount: 79.99, dueDate: .now.addingTimeInterval(86_400 * 5), repeatsMonthly: true))

        return container
    }
}
