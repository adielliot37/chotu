import Foundation

struct Contact: Identifiable, Codable {
    var id = UUID()
    var name: String
    var phone: String
}

struct Medicine: Identifiable, Codable {
    var id = UUID()
    var name: String
    var time: Date
}

struct HelpAlert: Identifiable, Codable {
    var id = UUID()
    var text: String
    /// Nil when the pendant restarted before its clock was set.
    var date: Date?
    /// Pendant sequence and raw time, used to skip repeats.
    var key = ""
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
        Medicine(name: "BP tablet", time: at(8)),
        Medicine(name: "Calcium", time: at(20)),
    ]
    static let alerts = [
        HelpAlert(text: "Asked for help", date: Date().addingTimeInterval(-7200)),
        HelpAlert(text: "Said she fell down", date: Date().addingTimeInterval(-180000)),
    ]

    private static func at(_ hour: Int) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: Date()) ?? Date()
    }
}
