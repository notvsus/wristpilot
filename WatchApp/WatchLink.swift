import Foundation
import WatchConnectivity

@MainActor
final class WatchLink: NSObject, ObservableObject {
    var onConfig: ((ServerConfig) -> Void)?
    private var activated = false

    func activate() {
        guard WCSession.isSupported() else { return }
        if activated {
            requestConfig()
            return
        }
        activated = true
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    func requestConfig() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated else { return }
        if session.isReachable {
            session.sendMessage(["request": "config"], replyHandler: { [weak self] reply in
                guard let config = ServerConfig(applicationContext: reply) else { return }
                DispatchQueue.main.async {
                    self?.onConfig?(config)
                }
            }, errorHandler: { _ in
                session.transferUserInfo(["request": "config"])
            })
        } else {
            session.transferUserInfo(["request": "config"])
        }
    }
}

extension WatchLink: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        Task { @MainActor in
            if activationState == .activated {
                self.requestConfig()
            }
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        guard let config = ServerConfig(applicationContext: applicationContext) else { return }
        Task { @MainActor in
            self.onConfig?(config)
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        if let config = ServerConfig(applicationContext: message) {
            Task { @MainActor in
                self.onConfig?(config)
            }
        }
    }
}
