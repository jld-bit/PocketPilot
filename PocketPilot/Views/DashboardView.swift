import SwiftUI
import SwiftData

struct DashboardView: View {
    @Query private var transactions: [TransactionEntry]
    @Query private var budgets: [CategoryBudget]
    @StateObject private var viewModel = DashboardViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                remainingBudgetCard
                spendingCard
                recentTransactionsCard
            }
            .padding()
        }
        .background(
            LinearGradient(colors: [.purple.opacity(0.15), .blue.opacity(0.05)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        )
        .navigationTitle("Dashboard")
    }

    private var remainingBudgetCard: some View {
        let remaining = viewModel.remainingBudget(monthlyBudgets: budgets, transactions: transactions)
        return SummaryCard(title: "Remaining This Month", subtitle: "Across your category budgets") {
            Text(remaining, format: .currency(code: "USD"))
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(remaining >= 0 ? .green : .red)
        }
    }

    private var spendingCard: some View {
        let spends = viewModel.spendingByCategory(transactions: transactions)
        return SummaryCard(title: "Spending by Category", subtitle: "Current month") {
            RingChartView(items: spends)
                .frame(height: 180)
            VStack(spacing: 8) {
                ForEach(spends.prefix(4)) { item in
                    HStack {
                        Label(item.category.displayName, systemImage: item.category.iconName)
                            .foregroundStyle(item.category.color)
                        Spacer()
                        Text(item.spent, format: .currency(code: "USD"))
                            .fontWeight(.semibold)
                    }
                }
            }
        }
    }

    private var recentTransactionsCard: some View {
        let recents = viewModel.recentTransactions(from: transactions)
        return SummaryCard(title: "Recent Transactions", subtitle: "Latest activity") {
            ForEach(recents) { tx in
                HStack {
                    VStack(alignment: .leading) {
                        Text(tx.category.displayName)
                            .fontWeight(.semibold)
                        Text(tx.note.isEmpty ? "No note" : tx.note)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(tx.amount, format: .currency(code: "USD"))
                        .foregroundStyle(tx.type == .expense ? .red : .green)
                }
                Divider()
            }
        }
    }
}

private struct SummaryCard<Content: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.headline)
            Text(subtitle).font(.caption).foregroundStyle(.secondary)
            content
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
    }
}

private struct RingChartView: View {
    let items: [CategorySpend]

    private var total: Double {
        items.reduce(0) { $0 + $1.spent }
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    let start = items.prefix(index).reduce(0) { $0 + $1.spent } / max(total, 1)
                    let end = (items.prefix(index + 1).reduce(0) { $0 + $1.spent }) / max(total, 1)

                    Circle()
                        .trim(from: start, to: end)
                        .stroke(item.category.color, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }

                VStack {
                    Text("Total")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(total, format: .currency(code: "USD"))
                        .font(.title3.bold())
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }
}
