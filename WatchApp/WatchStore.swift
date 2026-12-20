import Foundation
import SwiftUI

struct PendingPermission: Identifiable, Hashable, Sendable {
    let request: PermissionRequest
    let sessionID: String
    let sessionTitle: String
    let sessionRunning: Bool

    var id: String { request.id }
}

@MainActor
final class WatchStore: ObservableObject {
    @Published var config: ServerConfig?
    @Published var sessions: [OCSession] = []
    @Published var permissions: [PendingPermission] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var lastUpdated: Date?
    @Published var actionMessage: String?

    private var client: OpenCodeClient?
    private var refreshing = false

    init() {
        if let saved = ConfigStore.load() {
            apply(saved)
        }
    }

    private func apply(_ config: ServerConfig) {
        self.config = config
        self.client = try? OpenCodeClient(config: config)
    }

    func setConfig(_ config: ServerConfig) {
        guard config != self.config else { return }
        ConfigStore.save(config)
        apply(config)
        Task { await refresh() }
    }

    func saveManualConfig(url: String, password: String) {
        let config = ServerConfig(url: url, password: password)
        ConfigStore.save(config)
        apply(config)
        errorMessage = nil
        Task { await refresh() }
    }

    func clearConfig() {
        ConfigStore.clear()
        config = nil
        client = nil
        sessions = []
        permissions = []
        errorMessage = nil
    }

    func refresh() async {
        guard let client else { return }
        guard !refreshing else { return }
        refreshing = true
        isLoading = true
        defer {
            refreshing = false
            isLoading = false
        }
        do {
            let fetched = try await client.sessions(limit: 25)
            let pending = await fetchPermissions(client: client, sessions: fetched)
            sessions = fetched
            permissions = pending
            errorMessage = nil
            lastUpdated = Date()
        } catch {
            errorMessage = friendly(error)
        }
    }

    private func fetchPermissions(client: OpenCodeClient, sessions: [OCSession]) async -> [PendingPermission] {
        await withTaskGroup(of: [PendingPermission].self) { group in
            for session in sessions {
                group.addTask {
                    do {
                        let requests = try await client.permissions(sessionID: session.id)
                        return requests.map {
                            PendingPermission(
                                request: $0,
                                sessionID: session.id,
                                sessionTitle: session.displayTitle,
                                sessionRunning: session.isRunning
                            )
                        }
                    } catch {
                        return []
                    }
                }
            }
            var all: [PendingPermission] = []
            for await list in group {
                all.append(contentsOf: list)
            }
            return all.sorted {
                $0.sessionTitle.localizedCaseInsensitiveCompare($1.sessionTitle) == .orderedAscending
            }
        }
    }

    func decide(_ item: PendingPermission, decision: String) async {
        guard let client else { return }
        actionMessage = nil
        do {
            try await client.reply(sessionID: item.sessionID, requestID: item.request.id, decision: decision)
            permissions.removeAll { $0.id == item.id }
            actionMessage = decision == "reject" ? "Denied" : (decision == "always" ? "Always allowed" : "Allowed once")
            await refresh()
        } catch {
            errorMessage = friendly(error)
        }
    }

    func sendPrompt(sessionID: String, text: String) async -> Bool {
        guard let client else { return false }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        do {
            try await client.prompt(sessionID: sessionID, text: trimmed)
            actionMessage = "Message queued"
            return true
        } catch {
            errorMessage = friendly(error)
            return false
        }
    }

    func pendingCount(for sessionID: String) -> Int {
        permissions.filter { $0.sessionID == sessionID }.count
    }

    private func friendly(_ error: Error) -> String {
        if let apiError = error as? OpenCodeError {
            switch apiError {
            case .invalidURL: return "Bad server URL"
            case .unauthorized: return "Wrong password"
            case .http(let code, _): return "Server error \(code)"
            case .decoding: return "Unexpected server reply"
            }
        }
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet: return "No internet"
            case .cannotConnectToHost, .cannotFindHost: return "Can't reach server"
            case .timedOut: return "Server timed out"
            case .secureConnectionFailed: return "TLS error"
            default: break
            }
        }
        return error.localizedDescription
    }
}
