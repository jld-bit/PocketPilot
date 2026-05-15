import SwiftUI

#Preview("PocketPilot Dashboard") {
    RootView()
        .modelContainer(PreviewSeeder.makeContainer())
        .environmentObject(MonetizationManager())
        .environmentObject(NotificationManager())
}
