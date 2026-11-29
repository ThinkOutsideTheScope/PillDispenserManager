import SwiftUI
 
@main
struct PillDispenserManagerApp: App {
	@StateObject private var ble = BLEManager()
    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(ble)
        }
    }
}