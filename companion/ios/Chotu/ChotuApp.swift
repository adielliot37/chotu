import SwiftUI

@main
struct ChotuApp: App {
    @StateObject private var store = Store()
    @StateObject private var ble = BLEManager()
    private let notifier = Notifier()

    var body: some Scene {
        WindowGroup {
            TabView {
                DeviceView().tabItem { Label("Device", systemImage: "circle.circle") }
                FamilyView().tabItem { Label("Family", systemImage: "person.2") }
                MedicineView().tabItem { Label("Medicine", systemImage: "pills") }
                AlertsView().tabItem { Label("Alerts", systemImage: "bell") }
                SettingsView().tabItem { Label("Settings", systemImage: "gearshape") }
            }
            .environmentObject(store)
            .environmentObject(ble)
            .tint(.black)
            .preferredColorScheme(.light)
            .onAppear {
                ble.onAlert = { alert in
                    if store.add(alert) { notifier.show(alert) }
                }
                updateBluetooth(demo: store.demoMode)
            }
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
