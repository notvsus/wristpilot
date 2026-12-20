import Foundation
import WatchConnectivity
import SwiftUI

@MainActor
final class HostModel: NSObject, ObservableObject {
    @Published var url: String = ""
    @Published var password: String = ""
    @Published var status: String?
    @Published var isError = false
    @Published var busy = false
    @Published var watchReachable = false

    private var session: WCSession?

    override init() {
        super.init()
        if let config = ConfigStore.load() {
            url = config.url
            password = config.password
        }
        activate()
    }

    var config: ServerConfig {
        ServerConfig(url: url, password: password)
    }

    private func activate() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
        self.session = session
    }

    func testAndSave() async {
        let cfg = config
        guard cfg.isValid else {
            status = "Enter a valid http(s) URL and password."
            isError = true
            return
        }
        busy = true
        defer { busy = false }
        do {
            let info = try await OpenCodeClient(config: cfg).serverInfo()
            ConfigStore.save(cfg)
            status = "Connected to \(info.hostname ?? "server") (OpenCode \(info.version)). Saved and sent to Watch."
            isError = false
            pushToWatch(cfg)
        } catch {
            status = "Connection failed: \(error.localizedDescription)"
            isError = true
        }
    }

    func pushToWatch(_ config: ServerConfig) {
        guard let session, session.activationState == .activated else { return }
        try? session.updateApplicationContext(["serverConfig": config.dictionary])
        watchReachable = session.isReachable
    }
}

extension HostModel: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        Task { @MainActor in
            self.watchReachable = session.isReachable
            if let config = ConfigStore.load() {
                self.pushToWatch(config)
            }
        }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        Task { @MainActor in
            self.watchReachable = session.isReachable
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void) {
        if message["request"] as? String == "config", let config = ConfigStore.load() {
            replyHandler(["serverConfig": config.dictionary])
        } else {
            replyHandler([:])
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        if userInfo["request"] as? String == "config", let config = ConfigStore.load() {
            Task { @MainActor in
                self.pushToWatch(config)
            }
        }
    }
}
