import SwiftUI

struct SessionDetailView: View {
    let session: OCSession
    @EnvironmentObject var store: WatchStore
    @State private var draft = ""
    @State private var sending = false
    @State private var sent = false

    private var sessionPermissions: [PendingPermission] {
        store.permissions.filter { $0.sessionID == session.id }
    }

    var body: some View {
        List {
            Section("Session") {
                Text(session.displayTitle)
                    .font(.headline)
                Text(session.statusLabel)
                    .font(.caption)
                    .foregroundStyle(session.isRunning ? .orange : .secondary)
            }
            if !sessionPermissions.isEmpty {
                Section("Waiting") {
                    ForEach(sessionPermissions) { item in
                        NavigationLink {
                            PermissionDetailView(item: item)
                        } label: {
                            PermissionSummaryRow(item: item)
                        }
                    }
                }
            }
            Section("Send message") {
                TextField("Message", text: $draft)
                Button {
                    Task {
                        sending = true
                        let ok = await store.sendPrompt(sessionID: session.id, text: draft)
                        sending = false
                        if ok {
                            draft = ""
                            sent = true
                        }
                    }
                } label: {
                    Label(sending ? "Sending..." : "Send", systemImage: "paperplane.fill")
                }
                .disabled(sending || draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                if sent {
                    Text("Queued")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }
        }
        .navigationTitle("Session")
    }
}
