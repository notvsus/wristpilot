import Foundation

struct ServerConfig: Codable, Equatable {
    var url: String
    var password: String

    init(url: String, password: String) {
        self.url = url
        self.password = password
    }

    init?(dictionary: [String: Any]) {
        guard let url = dictionary["url"] as? String,
              let password = dictionary["password"] as? String else { return nil }
        self.url = url
        self.password = password
    }

    init?(applicationContext: [String: Any]) {
        guard let dict = applicationContext["serverConfig"] as? [String: Any] else { return nil }
        self.init(dictionary: dict)
    }

    var trimmedURL: String {
        url.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isValid: Bool {
        guard let parsed = URL(string: trimmedURL),
              let scheme = parsed.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              parsed.host != nil else { return false }
        return !password.isEmpty
    }

    var dictionary: [String: String] {
        ["url": trimmedURL, "password": password]
    }
}

enum ConfigStore {
    private static let service = "com.notvsus.opencodewatch.config"
    private static let account = "server"

    static func load() -> ServerConfig? {
        guard let data = KeychainStore.read(service: service, account: account) else { return nil }
        return try? JSONDecoder().decode(ServerConfig.self, from: data)
    }

    static func save(_ config: ServerConfig) {
        if let data = try? JSONEncoder().encode(config) {
            KeychainStore.save(data, service: service, account: account)
        }
    }

    static func clear() {
        KeychainStore.delete(service: service, account: account)
    }
}
