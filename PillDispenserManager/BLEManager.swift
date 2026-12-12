import CoreBluetooth

final class BLEManager: NSObject, ObservableObject {
    @Published var state: CBManagerState = .unknown
    @Published var discovered: [CBPeripheral] = []
    @Published var connected: CBPeripheral?
    @Published var lastValue: Data?

    private var central: CBCentralManager!
    private let serviceUUID = CBUUID(string: "3cc4d26f-2fd0-410d-8139-c6b50a60e02f")
	private let timestampCharUUID = CBUUID(string: "7e0ad481-ed58-4fde-b54b-411beaa93d5d")

    override init() {
        super.init()
        // Creating the manager triggers the permission prompt
        central = CBCentralManager(delegate: self, queue: .main)
    }

    func startScan() {
        guard central.state == .poweredOn else { return }
        discovered.removeAll()
        central.scanForPeripherals(withServices: [serviceUUID])
    }

    func stopScan() { central.stopScan() }

    func connect(_ peripheral: CBPeripheral) {
        stopScan()
        peripheral.delegate = self
        central.connect(peripheral) // keep a strong reference (see `discovered`/`connected`)
    }

    func disconnect() {
        if let p = connected { central.cancelPeripheralConnection(p) }
    }
}

extension BLEManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        state = central.state
        if central.state == .poweredOn { startScan() }
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any],
                        rssi RSSI: NSNumber) {
        if !discovered.contains(where: { $0.identifier == peripheral.identifier }) {
            discovered.append(peripheral)
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        connected = peripheral
        peripheral.discoverServices([serviceUUID])
    }

    func centralManager(_ central: CBCentralManager,
                        didDisconnectPeripheral peripheral: CBPeripheral,
                        error: Error?) {
        connected = nil
    }
}

extension BLEManager: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        peripheral.services?.forEach {
            peripheral.discoverCharacteristics([timestampCharUUID], for: $0)
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService,
                    error: Error?) {
        service.characteristics?.forEach {
            if $0.properties.contains(.notify) {
                peripheral.setNotifyValue(true, for: $0)
            }
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateValueFor characteristic: CBCharacteristic,
                    error: Error?) {
        lastValue = characteristic.value
    }
}