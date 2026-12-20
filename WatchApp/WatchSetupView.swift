import SwiftUI

struct WatchSetupView: View {
    @EnvironmentObject var store: WatchStore
    @State private var url = ""
    @State private var password = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                Text("OpenCode Watch")
                    .font(.headline)
                Text("Open the iPhone app once to sync server settings, or enter them here.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                TextField("Server URL", text: $url)
                SecureField("Password", text: $password)
                Button("Connect") {
                    store.saveManualConfig(url: url, password: password)
                }
                .disabled(url.isEmpty || password.isEmpty)
                if let error = store.errorMessage {
                    Text(error)
                        .font(.caption2)
                        .foregroundStyle(.red)
                }
            }
        }
    }
}

struct WatchSettingsView: View {
    @EnvironmentObject var store: WatchStore
    @Environment(\.dismiss) private var dismiss
    @State private var url = ""
    @State private var password = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                Text("Server")
                    .font(.headline)
                TextField("Server URL", text: $url)
                SecureField("Password", text: $password)
                Button("Save & Refresh") {
                    store.saveManualConfig(url: url, password: password)
                    dismiss()
                }
                .disabled(url.isEmpty || password.isEmpty)
                Button("Clear", role: .destructive) {
                    store.clearConfig()
                    dismiss()
                }
            }
        }
        .onAppear {
            if let config = store.config {
                url = config.url
                password = config.password
            }
        }
    }
}
