import SwiftUI

struct ContentView: View {
	@State private var connected = false
	@EnvironmentalObject var ble: BLEManager
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Nearby devices")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                if ble.discovered.isEmpty {
                    Text("Scanning…")
                        .foregroundStyle(.secondary)
                }

                ForEach(ble.discovered, id: \.identifier) { peripheral in
                    Button {
                        ble.connect(peripheral)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(peripheral.name ?? "Unknown")
                                    .font(.body)
                                Text(peripheral.identifier.uuidString)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
    }
}

#Preview {
    ContentView()
}