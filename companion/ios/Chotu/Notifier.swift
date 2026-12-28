import UserNotifications

/// Shows pendant alerts and medicine reminders as notifications on this phone only.
final class Notifier: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    @Published private(set) var blocked = false

    private let center = UNUserNotificationCenter.current()

    override init() {
        super.init()
        center.delegate = self
    }

    func start() {
        center.requestAuthorization(options: [.alert, .sound]) { _, _ in self.check() }
    }

    func check() {
        center.getNotificationSettings { settings in
            DispatchQueue.main.async { self.blocked = settings.authorizationStatus == .denied }
        }
    }

    func show(_ alert: HelpAlert) {
        send(id: alert.key, text: alert.text, trigger: nil)
    }

    func test() {
        send(id: "test", text: "Test. Alerts from the pendant will look like this.", trigger: nil)
    }

    /// One reminder a day for each medicine. Replaces the old set.
    func remind(_ medicines: [Medicine]) {
        center.removeAllPendingNotificationRequests()
        for medicine in medicines {
            let time = Calendar.current.dateComponents([.hour, .minute], from: medicine.time)
            send(id: medicine.id.uuidString, text: "Medicine time: \(medicine.name)",
                 trigger: UNCalendarNotificationTrigger(dateMatching: time, repeats: true))
        }
    }

    private func send(id: String, text: String, trigger: UNNotificationTrigger?) {
        let content = UNMutableNotificationContent()
        content.title = "Chotu"
        content.body = text
        content.sound = .default
        center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    /// Without this, iOS hides notifications while the app is open.
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}
