import CoreBluetooth

/// Reads pendant status over BLE. UUIDs match firmware/README.md.
/// STUB: the audio stream is not received yet.
final class BLEManager: NSObject, ObservableObject {
    enum Status: String {
        case off = "Bluetooth off"
        case searching = "Searching"
        case connected = "Connected"
        case active = "Active"
    }

    @Published private(set) var status = Status.off
    @Published private(set) var battery: Int?
    @Published private(set) var firmware = UserDefaults.standard.string(forKey: "firmware") {
        didSet { UserDefaults.standard.set(firmware, forKey: "firmware") }
    }
    @Published private(set) var lastSeen = UserDefaults.standard.object(forKey: "lastSeen") as? Date {
        didSet { UserDefaults.standard.set(lastSeen, forKey: "lastSeen") }
    }

    /// Must save the alert before returning. The pendant deletes its copy after that.
    var onAlert: ((HelpAlert) -> Void)?

    private let chotuService = CBUUID(string: "C4070001-5E0A-4B1D-9C3E-2F6A7B8C9D00")
    private let stateChar = CBUUID(string: "C4070003-5E0A-4B1D-9C3E-2F6A7B8C9D00")
    private let eventChar = CBUUID(string: "C4070004-5E0A-4B1D-9C3E-2F6A7B8C9D00")
    private let confirmChar = CBUUID(string: "C4070005-5E0A-4B1D-9C3E-2F6A7B8C9D00")
    private let clockChar = CBUUID(string: "C4070006-5E0A-4B1D-9C3E-2F6A7B8C9D00")
    private let batteryService = CBUUID(string: "180F")
    private let batteryChar = CBUUID(string: "2A19")
    private let infoService = CBUUID(string: "180A")
    private let firmwareChar = CBUUID(string: "2A26")

    private var central: CBCentralManager?
    private var pendant: CBPeripheral?
    private var running = false

    func start() {
        running = true
        if central == nil {
            // Shows the Bluetooth permission prompt the first time.
            central = CBCentralManager(delegate: self, queue: nil)
        } else {
            scan()
        }
    }

    func stop() {
        running = false
        central?.stopScan()
        if let pendant { central?.cancelPeripheralConnection(pendant) }
        pendant = nil
        battery = nil
        status = .off
    }

    private func scan() {
        guard running, let central, central.state == .poweredOn else { return }
        status = .searching
        central.scanForPeripherals(withServices: [chotuService])
    }

    private func lost(_ peripheral: CBPeripheral) {
        guard peripheral == pendant else { return }
        pendant = nil
        battery = nil
        scan()
    }
}

extension BLEManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            scan()
        } else {
            pendant = nil
            battery = nil
            status = .off
        }
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any], rssi RSSI: NSNumber) {
        guard running, pendant == nil else { return }
        central.stopScan()
        pendant = peripheral
        peripheral.delegate = self
        central.connect(peripheral)
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        guard peripheral == pendant else { return }
        status = .connected
        lastSeen = Date()
        peripheral.discoverServices([chotuService, batteryService, infoService])
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        lost(peripheral)
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        if peripheral == pendant { lastSeen = Date() }
        lost(peripheral)
    }
}

extension BLEManager: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        for service in peripheral.services ?? [] {
            peripheral.discoverCharacteristics(
                [stateChar, eventChar, confirmChar, clockChar, batteryChar, firmwareChar], for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        let characteristics = service.characteristics ?? []
        // Clock first, so events arrive with real times.
        if let clock = characteristics.first(where: { $0.uuid == clockChar }) {
            peripheral.writeValue(bytes(UInt32(Date().timeIntervalSince1970)), for: clock, type: .withResponse)
        }
        for characteristic in characteristics {
            if characteristic.properties.contains(.read) {
                peripheral.readValue(for: characteristic)
            }
            if characteristic.properties.contains(.notify) {
                peripheral.setNotifyValue(true, for: characteristic)
            }
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard error == nil, peripheral == pendant, let data = characteristic.value, let first = data.first else { return }
        lastSeen = Date()
        switch characteristic.uuid {
        case stateChar: status = first == 1 ? .active : .connected
        case batteryChar: battery = Int(first)
        case firmwareChar: firmware = String(data: data, encoding: .utf8)
        case eventChar: receive(event: [UInt8](data), from: peripheral, in: characteristic.service)
        default: break
        }
    }

    /// Event layout is in firmware/README.md.
    private func receive(event: [UInt8], from peripheral: CBPeripheral, in service: CBService?) {
        guard event.count == 12, let onAlert else { return }
        let seq = number(event[0..<4])
        let time = number(event[4..<8])
        let date = event[10] == 1 ? Date(timeIntervalSince1970: TimeInterval(time)) : nil
        let key = "\(seq)-\(time)"

        switch event[8] {
        case 1: onAlert(HelpAlert(text: "Help button pressed", date: date, key: key))
        case 3: onAlert(HelpAlert(text: "Battery low, \(event[9])%", date: date, key: key))
        default: break
        }

        if let confirm = service?.characteristics?.first(where: { $0.uuid == confirmChar }) {
            peripheral.writeValue(bytes(seq), for: confirm, type: .withResponse)
        }
    }

    private func number(_ bytes: ArraySlice<UInt8>) -> UInt32 {
        bytes.reversed().reduce(0) { $0 << 8 | UInt32($1) }
    }

    private func bytes(_ value: UInt32) -> Data {
        withUnsafeBytes(of: value.littleEndian) { Data($0) }
    }
}
