import CoreBluetooth

/// Reads pendant status over BLE. UUIDs match firmware/README.md.
/// STUB: the audio stream is not received yet.
final class BLEManager: NSObject, ObservableObject {
    enum Status: String {
        case off = "Bluetooth unavailable"
        case searching = "Searching"
        case connected = "Connected"
        case active = "Active"
    }

    @Published private(set) var status = Status.off
    @Published private(set) var battery: Int?
    @Published private(set) var firmware: String?
    @Published private(set) var lastSeen: Date?

    private let chotuService = CBUUID(string: "C4070001-5E0A-4B1D-9C3E-2F6A7B8C9D00")
    private let stateChar = CBUUID(string: "C4070003-5E0A-4B1D-9C3E-2F6A7B8C9D00")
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
        scan()
    }
}

extension BLEManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            scan()
        } else {
            pendant = nil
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
            peripheral.discoverCharacteristics([stateChar, batteryChar, firmwareChar], for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        for characteristic in service.characteristics ?? [] {
            peripheral.readValue(for: characteristic)
            if characteristic.properties.contains(.notify) {
                peripheral.setNotifyValue(true, for: characteristic)
            }
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard peripheral == pendant, let data = characteristic.value, let first = data.first else { return }
        lastSeen = Date()
        switch characteristic.uuid {
        case stateChar: status = first == 1 ? .active : .connected
        case batteryChar: battery = Int(first)
        case firmwareChar: firmware = String(data: data, encoding: .utf8)
        default: break
        }
    }
}
