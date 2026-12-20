import SwiftUI

struct SetupView: View {
    @EnvironmentObject var model: HostModel

    var body: some View {
        NavigationStack {
            Form {
                Section("OpenCode server") {
                    TextField("https://your-server.opentunnel.xyz", text: $model.url)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    SecureField("Server password", text: $model.password)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section {
                    Button {
                        Task { await model.testAndSave() }
                    } label: {
                        HStack {
                            Spacer()
                            if model.busy {
                                ProgressView()
                            } else {
                                Text("Test & Save")
                                    .fontWeight(.semibold)
                            }
                            Spacer()
                        }
                    }
                    .disabled(model.busy || model.url.isEmpty || model.password.isEmpty)
                } footer: {
                    Text("Saves the server settings in Keychain and sends them to the paired Apple Watch app.")
                }

                if let status = model.status {
                    Section("Status") {
                        Text(status)
                            .foregroundStyle(model.isError ? .red : .green)
                    }
                }

                Section("How it works") {
                    Text("The Watch app connects directly to your OpenCode server over HTTPS. Open this iPhone app at least once after installing the Watch app so it can sync these server settings.")
                    Text(model.watchReachable ? "Watch app reachable" : "Watch app not currently reachable (still saved for when it launches)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("OpenCode Watch")
        }
    }
}
