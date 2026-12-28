import SwiftUI

@main
struct ChotuApp: App {
    @StateObject private var store = Store()
    @StateObject private var ble = BLEManager()
    @StateObject private var notifier = Notifier()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            TabView {
                HomeView().tabItem { Label("Home", systemImage: "circle.circle") }
                FamilyView().tabItem { Label("Family", systemImage: "person.2") }
                MedicineView().tabItem { Label("Medicine", systemImage: "pills") }
                AlertsView().tabItem { Label("Alerts", systemImage: "bell") }
                SettingsView().tabItem { Label("Settings", systemImage: "gearshape") }
            }
            .environmentObject(store)
            .environmentObject(ble)
            .environmentObject(notifier)
            .tint(.black)
            .preferredColorScheme(.light)
            .onAppear {
                ble.onAlert = { alert in
                    if store.add(alert) { notifier.show(alert) }
                }
                updateBluetooth(demo: store.demoMode)
                notifier.remind(store.medicines)
            }
            .onChange(of: store.medicines) { notifier.remind($0) }
            .onChange(of: phase) { if $0 == .active { notifier.check() } }
            .onChange(of: store.demoMode) { updateBluetooth(demo: $0) }
        }
    }

    private func updateBluetooth(demo: Bool) {
        if demo {
            ble.stop()
        } else {
            notifier.start()
            ble.start()
        }
    }
}
