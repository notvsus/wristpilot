import SwiftUI

struct WatchRootView: View {
    @EnvironmentObject var store: WatchStore
    @EnvironmentObject var link: WatchLink
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            Group {
                if store.config == nil && !store.isLoading {
                    WatchSetupView()
                } else {
                    List {
                        if let error = store.errorMessage {
                            Section {
                                Text(error)
                                    .font(.footnote)
                                    .foregroundStyle(.red)
                            }
                        }
                        if !store.permissions.isEmpty {
                            Section("Waiting (\(store.permissions.count))") {
                                ForEach(store.permissions) { item in
                                    NavigationLink {
                                        PermissionDetailView(item: item)
                                    } label: {
                                        PermissionSummaryRow(item: item)
                                    }
                                }
                            }
                        }
                        Section("Sessions") {
                            if store.sessions.isEmpty && !store.isLoading {
                                Text("No sessions")
                                    .foregroundStyle(.secondary)
                            }
                            ForEach(store.sessions) { session in
                                NavigationLink {
                                    SessionDetailView(session: session)
                                } label: {
                                    SessionRow(session: session, pending: store.pendingCount(for: session.id))
                                }
                            }
                        }
                        Section {
                            Button {
                                showSettings = true
                            } label: {
                                Label("Server Settings", systemImage: "gearshape")
                            }
                        }
                    }
                    .overlay {
                        if store.isLoading && store.sessions.isEmpty {
                            ProgressView()
                        }
                    }
                    .refreshable {
                        await store.refresh()
                    }
                }
            }
            .navigationTitle("WristPilot")
            .sheet(isPresented: $showSettings) {
                WatchSettingsView()
            }
            .task {
                while !Task.isCancelled {
                    await store.refresh()
                    try? await Task.sleep(nanoseconds: 8_000_000_000)
                }
            }
        }
    }
}

struct SessionRow: View {
    let session: OCSession
    let pending: Int

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(session.isRunning ? Color.orange : Color.green)
                .frame(width: 7, height: 7)
            VStack(alignment: .leading, spacing: 1) {
                Text(session.displayTitle)
                    .font(.headline)
                    .lineLimit(2)
                Text(session.statusLabel)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 2)
            if pending > 0 {
                Text("\(pending)")
                    .font(.caption)
                    .bold()
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.orange.opacity(0.3))
                    .clipShape(Capsule())
            }
        }
    }
}

struct PermissionSummaryRow: View {
    let item: PendingPermission

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(item.sessionTitle)
                .font(.headline)
                .lineLimit(2)
            Text(item.request.action)
                .font(.caption)
                .foregroundStyle(.orange)
            if let first = item.request.resources.first, !first.isEmpty {
                Text(first)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            if item.request.resources.count > 1 {
                Text("+\(item.request.resources.count - 1) more")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
