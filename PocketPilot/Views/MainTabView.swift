import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            NavigationStack { DashboardView() }
                .tabItem { Label("Dashboard", systemImage: "chart.pie.fill") }

            NavigationStack { TransactionsView() }
                .tabItem { Label("Transactions", systemImage: "list.bullet.rectangle") }

            NavigationStack { BudgetsView() }
                .tabItem { Label("Budgets", systemImage: "gauge.with.dots.needle.50percent") }

            NavigationStack { GoalsAndBillsView() }
                .tabItem { Label("Goals", systemImage: "target") }
        }
        .tint(.purple)
    }
}
