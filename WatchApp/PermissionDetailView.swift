import SwiftUI

struct PermissionDetailView: View {
    let item: PendingPermission
    @EnvironmentObject var store: WatchStore
    @State private var busy = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                Text(item.sessionTitle)
                    .font(.headline)
                Text(item.request.action)
                    .font(.caption)
                    .foregroundStyle(.orange)
                if let message = item.request.message, !message.isEmpty {
                    Text(message)
                        .font(.caption)
                }
                Text(item.request.resources.joined(separator: "\n"))
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                Button {
                    Task {
                        busy = true
                        await store.decide(item, decision: "once")
                        busy = false
                    }
                } label: {
                    Label("Allow once", systemImage: "checkmark.circle.fill")
                }
                .tint(.green)
                .disabled(busy)

                Button {
                    Task {
                        busy = true
                        await store.decide(item, decision: "always")
                        busy = false
                    }
                } label: {
                    Label("Always allow", systemImage: "checkmark.circle")
                }
                .disabled(busy)

                Button {
                    Task {
                        busy = true
                        await store.decide(item, decision: "reject")
                        busy = false
                    }
                } label: {
                    Label("Deny", systemImage: "xmark.circle.fill")
                }
                .tint(.red)
                .disabled(busy)

                if let message = store.actionMessage {
                    Text(message)
                        .font(.caption2)
                        .foregroundStyle(.green)
                }
                if let error = store.errorMessage {
                    Text(error)
                        .font(.caption2)
                        .foregroundStyle(.red)
                }
            }
            .padding(.horizontal, 4)
        }
        .navigationTitle("Approval")
    }
}
