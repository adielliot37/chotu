import SwiftUI

struct DemoNote: View {
    @EnvironmentObject var store: Store

    var body: some View {
        if store.demoMode {
            Text("Demo data. Turn off in Settings.")
                .font(.footnote)
                .foregroundColor(.secondary)
        }
    }
}

struct DeviceView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var ble: BLEManager

    private var status: String { store.demoMode ? "Connected" : ble.status.rawValue }
    private var online: Bool { store.demoMode || ble.status == .connected || ble.status == .active }
    private var battery: Int? { store.demoMode ? 82 : ble.battery }
    private var firmware: String? { store.demoMode ? "0.2.0" : ble.firmware }
    private var lastSeen: Date? { store.demoMode ? Date() : ble.lastSeen }

    var body: some View {
        NavigationStack {
            List {
                VStack(spacing: 16) {
                    Circle()
                        .strokeBorder(.black, lineWidth: 2)
                        .background(Circle().fill(online ? .black : .white))
                        .frame(width: 96, height: 96)
                    Text(status).font(.title2)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
                .listRowSeparator(.hidden)

                LabeledContent("Battery", value: battery.map { "\($0)%" } ?? "Unknown")
                LabeledContent("Last seen", value: lastSeen?.formatted(date: .abbreviated, time: .shortened) ?? "Never")
                LabeledContent("Firmware", value: firmware ?? "Unknown")

                if !store.demoMode {
                    Text("Battery is a rough estimate.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                DemoNote()
            }
            .listStyle(.plain)
            .navigationTitle("Chotu")
        }
    }
}

struct FamilyView: View {
    @EnvironmentObject var store: Store
    @State private var name = ""
    @State private var phone = ""

    var body: some View {
        NavigationStack {
            List {
                DemoNote()
                if store.demoMode {
                    ForEach(Demo.contacts) { row($0) }
                } else {
                    ForEach(store.contacts) { row($0) }
                        .onDelete { store.contacts.remove(atOffsets: $0) }
                    Section("Add") {
                        TextField("Name", text: $name)
                        TextField("Phone", text: $phone).keyboardType(.phonePad)
                        Button("Save") {
                            store.contacts.append(Contact(name: name, phone: phone))
                            name = ""
                            phone = ""
                        }
                        .disabled(name.isEmpty || phone.isEmpty)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Family")
        }
    }

    private func row(_ contact: Contact) -> some View {
        LabeledContent(contact.name, value: contact.phone)
    }
}

struct MedicineView: View {
    @EnvironmentObject var store: Store
    @State private var name = ""
    @State private var time = Date()

    var body: some View {
        NavigationStack {
            List {
                DemoNote()
                if store.demoMode {
                    ForEach(Demo.medicines) { row($0) }
                } else {
                    ForEach(store.medicines) { row($0) }
                        .onDelete { store.medicines.remove(atOffsets: $0) }
                    Section("Add") {
                        TextField("Medicine", text: $name)
                        DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                        Button("Save") {
                            store.medicines.append(Medicine(name: name, time: time))
                            name = ""
                        }
                        .disabled(name.isEmpty)
                    }
                    Text("Saved as a list only. The app does not send reminders yet.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Medicine")
        }
    }

    private func row(_ medicine: Medicine) -> some View {
        LabeledContent(medicine.name, value: medicine.time.formatted(date: .omitted, time: .shortened))
    }
}

struct AlertsView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        NavigationStack {
            List {
                DemoNote()
                if !store.demoMode {
                    Text("Alerts from the pendant show on this phone only. Nobody is called or messaged yet. Do not rely on this app in an emergency.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                ForEach(store.demoMode ? Demo.alerts : store.alerts) { alert in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(alert.text)
                        Text(alert.date?.formatted(date: .abbreviated, time: .shortened) ?? "Time unknown")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Help alerts")
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField("Wake word", text: $store.wakeWord)
                } header: {
                    Text("Wake word")
                } footer: {
                    Text("Saved on this phone only. The pendant uses its button for now.")
                }
                Section {
                    Toggle("Demo mode", isOn: $store.demoMode)
                } footer: {
                    Text("Shows made up data without a pendant.")
                }
            }
            .listStyle(.plain)
            .navigationTitle("Settings")
        }
    }
}
