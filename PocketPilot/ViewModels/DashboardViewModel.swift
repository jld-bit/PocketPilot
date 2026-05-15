import Foundation

struct CategorySpend: Identifiable {
    let category: TransactionCategory
    let spent: Double

    var id: String { category.rawValue }
}

@MainActor
final class DashboardViewModel: ObservableObject {
    func remainingBudget(monthlyBudgets: [CategoryBudget], transactions: [TransactionEntry], month: Date = .now) -> Double {
        let key = month.monthKey
        let totalBudget = monthlyBudgets.filter { $0.monthKey == key }.reduce(0) { $0 + $1.limitAmount }
        let totalSpent = transactions
            .filter { $0.date.monthKey == key && $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
        return totalBudget - totalSpent
    }

    func spendingByCategory(transactions: [TransactionEntry], month: Date = .now) -> [CategorySpend] {
        let monthlyExpenses = transactions.filter { $0.date.monthKey == month.monthKey && $0.type == .expense }
        let grouped = Dictionary(grouping: monthlyExpenses, by: { $0.category })
        return grouped.map { category, entries in
            CategorySpend(category: category, spent: entries.reduce(0) { $0 + $1.amount })
        }
        .sorted { $0.spent > $1.spent }
    }

    func recentTransactions(from transactions: [TransactionEntry], limit: Int = 8) -> [TransactionEntry] {
        transactions
            .sorted { $0.date > $1.date }
            .prefix(limit)
            .map { $0 }
    }
}
