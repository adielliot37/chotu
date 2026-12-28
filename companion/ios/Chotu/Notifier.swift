import UserNotifications

/// Shows pendant alerts as notifications on this phone only.
final class Notifier: NSObject, UNUserNotificationCenterDelegate {
    private let center = UNUserNotificationCenter.current()

    func start() {
        center.delegate = self
        center.requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    func show(_ alert: HelpAlert) {
        let content = UNMutableNotificationContent()
        content.title = "Chotu"
        content.body = alert.text
        content.sound = .default
        center.add(UNNotificationRequest(identifier: alert.key, content: content, trigger: nil))
    }

    /// Without this, iOS hides notifications while the app is open.
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}
