import Foundation

struct Contact: Identifiable, Codable {
    var id = UUID()
    var name: String
    var phone: String
}

struct Medicine: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var time: Date
    var taken: Date?

    var takenToday: Bool { taken.map(Calendar.current.isDateInToday) ?? false }

    /// Minutes since midnight. Only the time of day matters, not the saved date.
    var minutes: Int {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }
}

struct HelpAlert: Identifiable, Codable {
    var id = UUID()
    var text: String
    /// Nil when the pendant restarted before its clock was set.
    var date: Date?
    /// Pendant sequence and raw time, used to skip repeats.
    var key = ""
    /// Nil or false until someone marks it done.
    var done: Bool?

    var isBattery: Bool { text.hasPrefix("Battery") }
}

/// Family setup, saved on this phone only. Nothing syncs to the server yet.
final class Store: ObservableObject {
    @Published var demoMode: Bool { didSet { defaults.set(demoMode, forKey: "demoMode") } }
    @Published var wakeWord: String { didSet { defaults.set(wakeWord, forKey: "wakeWord") } }
    @Published var contacts: [Contact] { didSet { save(contacts, "contacts") } }
    @Published var medicines: [Medicine] { didSet { save(medicines, "medicines") } }
    @Published var alerts: [HelpAlert] { didSet { save(alerts, "alerts") } }

    private let defaults = UserDefaults.standard

    init() {
        let defaults = UserDefaults.standard
        demoMode = defaults.object(forKey: "demoMode") as? Bool ?? true
        wakeWord = defaults.string(forKey: "wakeWord") ?? "Chotu"
        contacts = Self.load("contacts") ?? []
        medicines = Self.load("medicines") ?? []
        alerts = Self.load("alerts") ?? []
    }

    /// Returns false for a repeat.
    func add(_ alert: HelpAlert) -> Bool {
        guard !alerts.contains(where: { $0.key == alert.key }) else { return false }
        alerts.insert(alert, at: 0)
        return true
    }

    func toggleTaken(_ medicine: Medicine) {
        guard let i = medicines.firstIndex(where: { $0.id == medicine.id }) else { return }
        medicines[i].taken = medicines[i].takenToday ? nil : Date()
    }

    func markDone(_ alert: HelpAlert) {
        guard let i = alerts.firstIndex(where: { $0.id == alert.id }) else { return }
        alerts[i].done = true
    }

    private func save<T: Encodable>(_ value: T, _ key: String) {
        defaults.set(try? JSONEncoder().encode(value), forKey: key)
    }

    private static func load<T: Decodable>(_ key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}

/// Made up data for demo mode.
enum Demo {
    static let contacts = [
        Contact(name: "Rahul (grandson)", phone: "00000 00001"),
        Contact(name: "Sunita (daughter)", phone: "00000 00002"),
    ]
    static let medicines = [
        Medicine(name: "BP tablet", time: at(8), taken: Date()),
        Medicine(name: "Calcium", time: at(20)),
    ]
    static let alerts = [
        HelpAlert(text: "Help button pressed", date: Date().addingTimeInterval(-7200), done: true),
        HelpAlert(text: "Battery low, 18%", date: Date().addingTimeInterval(-180000), done: true),
    ]

    private static func at(_ hour: Int) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: Date()) ?? Date()
    }
}
