import Foundation
import UserNotifications

@MainActor
final class NotificationManager: ObservableObject {
    @Published private(set) var authorizationStatus: UNAuthorizationStatus = .notDetermined

    func requestPermissionIfNeeded() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        authorizationStatus = settings.authorizationStatus

        guard settings.authorizationStatus == .notDetermined else { return }

        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            authorizationStatus = granted ? .authorized : .denied
        } catch {
            authorizationStatus = .denied
        }
    }

    func schedule(reminder: BillReminder) async {
        let content = UNMutableNotificationContent()
        content.title = "Upcoming bill: \(reminder.name)"
        content.body = "Amount due: \(reminder.amount, format: .currency(code: "USD"))"
        content.sound = .default

        let calendar = Calendar.current
        let components: DateComponents
        if reminder.repeatsMonthly {
            let day = calendar.component(.day, from: reminder.dueDate)
            components = DateComponents(day: day, hour: 9)
        } else {
            components = calendar.dateComponents([.year, .month, .day], from: reminder.dueDate)
        }

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: reminder.repeatsMonthly)
        let request = UNNotificationRequest(identifier: reminder.notificationIdentifier, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    func removeNotification(id: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }
}
