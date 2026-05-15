import SwiftUI
import SwiftData

@main
struct PocketPilotApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            TransactionEntry.self,
            CategoryBudget.self,
            SavingsGoal.self,
            BillReminder.self,
            AppSettings.self
        ])

        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    @StateObject private var monetizationManager = MonetizationManager()
    @StateObject private var notificationManager = NotificationManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(monetizationManager)
                .environmentObject(notificationManager)
        }
        .modelContainer(sharedModelContainer)
    }
}
