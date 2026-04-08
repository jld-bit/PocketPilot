import SwiftUI
import SwiftData

struct BudgetsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var monetization: MonetizationManager
    @Query private var budgets: [CategoryBudget]

    @State private var selectedCategory: TransactionCategory = .groceries
    @State private var limitText = ""

    var body: some View {
        Form {
            Section("Monthly Budget Setup") {
                Picker("Category", selection: $selectedCategory) {
                    ForEach(Array(TransactionCategory.allCases.prefix(monetization.allowedCategoryCount))) { category in
                        Text(category.displayName).tag(category)
                    }
                }

                TextField("Limit", text: $limitText)
                    .keyboardType(.decimalPad)

                Button("Save Budget") {
                    saveBudget()
                }

                if !monetization.canCreateMultipleBudgets {
                    Text("Free plan includes one active budget and up to five categories.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Current Month") {
                ForEach(currentMonthBudgets) { budget in
                    HStack {
                        Text(budget.category.displayName)
                        Spacer()
                        Text(budget.limitAmount, format: .currency(code: "USD"))
                    }
                }
                .onDelete(perform: deleteBudget)
            }

            if !monetization.isPremiumUnlocked {
                PremiumUpsellCard()
            }
        }
        .navigationTitle("Budgets")
    }

    private var currentMonthBudgets: [CategoryBudget] {
        budgets.filter { $0.monthKey == Date().monthKey }
    }

    private func saveBudget() {
        guard let limit = Double(limitText), limit > 0 else { return }

        if !monetization.canCreateMultipleBudgets, !currentMonthBudgets.isEmpty {
            return
        }

        let budget = CategoryBudget(month: .now, category: selectedCategory, limitAmount: limit)
        modelContext.insert(budget)
        limitText = ""
    }

    private func deleteBudget(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(currentMonthBudgets[index])
        }
    }
}

private struct PremiumUpsellCard: View {
    @EnvironmentObject private var monetization: MonetizationManager

    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: 10) {
                Text("PocketPilot Premium")
                    .font(.headline)
                Text("Unlock unlimited budgets, goals, charts, reminders, and CSV export.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button("Upgrade") {
                    Task {
                        await monetization.loadProducts()
                        _ = await monetization.buyPremium()
                    }
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.vertical, 6)
        }
    }
}
