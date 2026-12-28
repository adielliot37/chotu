import SwiftUI

private let alertRed = Color(red: 0.80, green: 0.07, blue: 0.10)

private func clock(_ date: Date) -> String {
    date.formatted(date: .omitted, time: .shortened)
}

private func ago(_ date: Date) -> String {
    if Date().timeIntervalSince(date) < 60 { return "Just now" }
    return date.formatted(.relative(presentation: .named)).capitalizedFirst
}

private extension String {
    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}

struct Note: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(.footnote).foregroundStyle(.secondary)
    }
}

struct DemoNote: View {
    @EnvironmentObject var store: Store

    var body: some View {
        if store.demoMode {
            Text("Demo, not real data. Turn it off in Settings.")
                .font(.footnote.weight(.medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .overlay(Capsule().stroke(style: StrokeStyle(lineWidth: 1, dash: [4])))
                .listRowSeparator(.hidden)
        }
    }
}

struct CallButton: View {
    @Environment(\.openURL) private var openURL
    let contact: Contact

    var body: some View {
        Button {
            let number = contact.phone.filter { "+0123456789".contains($0) }
            if let url = URL(string: "tel:\(number)") { openURL(url) }
        } label: {
            Image(systemName: "phone.fill")
                .frame(width: 48, height: 48)
                .background(Circle().fill(.black))
                .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Call \(contact.name)")
    }
}

// MARK: - Home

/// The pendant on its cord. Filled when connected, rippling while searching.
struct PendantView: View {
    let online: Bool
    let searching: Bool

    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(.white.opacity(0.5)).frame(width: 1.5, height: 56)
            ZStack {
                if searching { Ripple() }
                Circle().fill(online ? .white : .black)
                Circle().strokeBorder(.white, lineWidth: 2)
                Text("छो")
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundStyle(online ? .black : .white)
            }
            .frame(width: 124, height: 124)
        }
        .accessibilityHidden(true)
    }
}

struct Ripple: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var out = false

    var body: some View {
        Circle()
            .stroke(.white, lineWidth: 1)
            .scaleEffect(out ? 1.7 : 1)
            .opacity(out ? 0 : 0.7)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeOut(duration: 2.2).repeatForever(autoreverses: false)) { out = true }
            }
    }
}

struct HomeView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var ble: BLEManager
    @EnvironmentObject var notifier: Notifier

    private var online: Bool { store.demoMode || ble.status == .connected || ble.status == .active }
    private var battery: Int? { store.demoMode ? 82 : ble.battery }
    private var firmware: String? { store.demoMode ? "0.2.0" : ble.firmware }
    private var lastSeen: Date? { store.demoMode ? Date() : ble.lastSeen }
    private var contacts: [Contact] { store.demoMode ? Demo.contacts : store.contacts }
    private var medicines: [Medicine] {
        (store.demoMode ? Demo.medicines : store.medicines).sorted { $0.minutes < $1.minutes }
    }
    private var openAlert: HelpAlert? { store.demoMode ? nil : store.alerts.first { $0.done != true } }

    private var hint: String {
        if store.demoMode { return "Demo, not a real pendant" }
        switch ble.status {
        case .off: return "Turn on Bluetooth and allow it for Chotu"
        case .searching: return "Switch the pendant on and keep it near. Close other apps that use it."
        case .connected: return "The help button is ready"
        case .active: return "Button pressed. The pendant mic is not ready yet."
        }
    }

    var body: some View {
        ScrollView {
            // Refreshes "2 minutes ago" and the day's medicines.
            TimelineView(.everyMinute) { _ in
                VStack(spacing: 0) {
                    hero
                    VStack(alignment: .leading, spacing: 28) {
                        if let openAlert { alertCard(openAlert) }
                        if notifier.blocked && !store.demoMode {
                            Label("Notifications are off, so alerts stay silent. Turn them on in iPhone Settings.",
                                  systemImage: "bell.slash.fill")
                                .font(.callout)
                                .foregroundStyle(alertRed)
                        }
                        medicineBlock
                        pendantBlock
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private var hero: some View {
        VStack(spacing: 20) {
            PendantView(online: online, searching: !store.demoMode && ble.status == .searching)
            VStack(spacing: 6) {
                Text(store.demoMode ? "Connected" : ble.status.rawValue)
                    .font(.system(.largeTitle, design: .serif).weight(.semibold))
                    .multilineTextAlignment(.center)
                Text(hint)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)
        }
        .foregroundStyle(.white)
        .padding(.bottom, 36)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 32).fill(.black))
        .padding(.horizontal, 12)
    }

    private func alertCard(_ alert: HelpAlert) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(alert.text).font(.title2.weight(.bold))
                Text(alert.date.map { "\(ago($0)), \(clock($0))" } ?? "Time unknown")
            }
            if !alert.isBattery, contacts.isEmpty {
                Text("Add family to call them from here.").font(.callout)
            }
            HStack(spacing: 12) {
                if !alert.isBattery, let first = contacts.first {
                    CallButton(contact: first)
                    Text("Call \(first.name)").font(.headline)
                }
                Spacer(minLength: 0)
                Button("Mark done") { store.markDone(alert) }
                    .font(.headline)
                    .frame(minHeight: 48)
            }
        }
        .foregroundStyle(.white)
        .tint(.white)
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 20).fill(alert.isBattery ? .black : alertRed))
    }

    private var medicineBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Medicine today").font(.system(.title2, design: .serif).weight(.semibold))
            if medicines.isEmpty {
                Note("None yet. Add them in the Medicine tab to get a daily reminder.")
            }
            ForEach(medicines) { MedicineRow(medicine: $0) }
        }
    }

    private var pendantBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pendant").font(.system(.title2, design: .serif).weight(.semibold))
            LabeledContent("Battery, rough", value: battery.map { "About \($0)%" } ?? "Not connected")
            LabeledContent("Last seen", value: lastSeen.map(ago) ?? "Never")
            LabeledContent("Firmware", value: firmware ?? "Unknown")
        }
    }
}

// MARK: - Family

struct FamilyView: View {
    @EnvironmentObject var store: Store
    @State private var adding = false
    @State private var name = ""
    @State private var phone = ""

    var body: some View {
        NavigationStack {
            List {
                DemoNote()
                if store.demoMode {
                    ForEach(Demo.contacts) { row($0, first: $0.id == Demo.contacts.first?.id) }
                } else {
                    if store.contacts.isEmpty {
                        Note("Add the people to call when help is needed.").listRowSeparator(.hidden)
                    }
                    ForEach(store.contacts) { row($0, first: $0.id == store.contacts.first?.id) }
                        .onDelete { store.contacts.remove(atOffsets: $0) }
                        .onMove { store.contacts.move(fromOffsets: $0, toOffset: $1) }
                    if !store.contacts.isEmpty {
                        Note("Hold and drag to change who is first. Swipe left to delete.")
                            .listRowSeparator(.hidden)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Family")
            .toolbar {
                if !store.demoMode {
                    Button { adding = true } label: { Image(systemName: "plus") }
                        .accessibilityLabel("Add family member")
                }
            }
            .sheet(isPresented: $adding) { form }
        }
    }

    private func row(_ contact: Contact, first: Bool) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(contact.name).font(.title3.weight(.medium))
                Text(first ? "\(contact.phone), first to call" : contact.phone)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            CallButton(contact: contact).disabled(store.demoMode).opacity(store.demoMode ? 0.3 : 1)
        }
        .padding(.vertical, 6)
    }

    private var form: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name).textContentType(.name)
                TextField("Phone", text: $phone).keyboardType(.phonePad)
            }
            .navigationTitle("Add family")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { adding = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.contacts.append(Contact(name: name, phone: phone))
                        name = ""
                        phone = ""
                        adding = false
                    }
                    .disabled(name.isEmpty || !phone.contains(where: \.isNumber))
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Medicine

struct MedicineRow: View {
    @EnvironmentObject var store: Store
    let medicine: Medicine

    var body: some View {
        Button { store.toggleTaken(medicine) } label: {
            HStack(spacing: 14) {
                Image(systemName: medicine.takenToday ? "checkmark.circle.fill" : "circle")
                    .font(.title)
                VStack(alignment: .leading, spacing: 2) {
                    Text(medicine.name).font(.title3.weight(.medium))
                    Text(medicine.takenToday ? "Marked taken at \(clock(medicine.taken ?? Date()))" : "Not marked taken")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(clock(medicine.time)).font(.headline)
            }
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(store.demoMode)
    }
}

struct MedicineView: View {
    @EnvironmentObject var store: Store
    @State private var adding = false
    @State private var name = ""
    @State private var time = Date()

    private var sorted: [Medicine] {
        (store.demoMode ? Demo.medicines : store.medicines).sorted { $0.minutes < $1.minutes }
    }

    var body: some View {
        NavigationStack {
            List {
                DemoNote()
                if sorted.isEmpty {
                    Note("Add each medicine and its time.").listRowSeparator(.hidden)
                }
                ForEach(sorted) { MedicineRow(medicine: $0) }
                    .onDelete { offsets in
                        let ids = offsets.map { sorted[$0].id }
                        store.medicines.removeAll { ids.contains($0.id) }
                    }
                    .deleteDisabled(store.demoMode)
                if !store.demoMode {
                    Note("Reminds you on this phone every day, even if already marked taken. The pendant does not remind yet.")
                        .listRowSeparator(.hidden)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Medicine")
            .toolbar {
                if !store.demoMode {
                    Button { adding = true } label: { Image(systemName: "plus") }
                        .accessibilityLabel("Add medicine")
                }
            }
            .sheet(isPresented: $adding) { form }
        }
    }

    private var form: some View {
        NavigationStack {
            Form {
                TextField("Medicine", text: $name)
                DatePicker("Every day at", selection: $time, displayedComponents: .hourAndMinute)
            }
            .navigationTitle("Add medicine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { adding = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.medicines.append(Medicine(name: name, time: time))
                        name = ""
                        adding = false
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Alerts

struct AlertsView: View {
    @EnvironmentObject var store: Store

    private var alerts: [HelpAlert] { store.demoMode ? Demo.alerts : store.alerts }

    var body: some View {
        NavigationStack {
            List {
                DemoNote()
                if alerts.isEmpty {
                    Note("No alerts. Hold the pendant button for 3 seconds to test.").listRowSeparator(.hidden)
                }
                ForEach(alerts) { row($0) }
                if !store.demoMode {
                    Note("Alerts show on this phone only. Nobody is called or messaged yet. Do not rely on this app in an emergency.")
                        .listRowSeparator(.hidden)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Alerts")
        }
    }

    private func row(_ alert: HelpAlert) -> some View {
        HStack(spacing: 14) {
            Image(systemName: alert.isBattery ? "battery.25" : "hand.raised.fill")
                .font(.title3)
                .foregroundStyle(alert.isBattery || alert.done == true ? .black : alertRed)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(alert.text).font(.title3.weight(.medium))
                Text(alert.date?.formatted(date: .abbreviated, time: .shortened) ?? "Time unknown")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if alert.done == true {
                Text("Done").font(.subheadline).foregroundStyle(.secondary)
            } else {
                Button("Mark done") { store.markDone(alert) }.buttonStyle(.bordered)
            }
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Settings

struct SettingsView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var notifier: Notifier

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("Demo mode", isOn: $store.demoMode).tint(.black)
                } footer: {
                    Text("Shows made up data without a pendant.")
                }
                Section {
                    Button("Send a test notification") {
                        notifier.start()
                        notifier.test()
                    }
                } footer: {
                    Text(notifier.blocked
                         ? "Notifications are off. Turn them on in iPhone Settings."
                         : "Check that you can see and hear alerts.")
                }
                Section {
                    TextField("Wake word", text: $store.wakeWord)
                } header: {
                    Text("Wake word")
                } footer: {
                    Text("Saved on this phone only. The pendant uses its button for now.")
                }
            }
            .navigationTitle("Settings")
        }
    }
}
