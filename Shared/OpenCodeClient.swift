import Foundation

struct ServerInfo: Codable, Sendable {
    let version: String
    let hostname: String?
    let urls: [String]?
}

struct OCTime: Codable, Hashable, Sendable {
    let created: Double?
    let updated: Double?
    let busy: Double?
    let idle: Double?
}

struct OCSession: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let title: String?
    let outcome: String?
    let time: OCTime?
    let parentID: String?
    let archived: Bool?

    var displayTitle: String {
        if let title, !title.isEmpty { return title }
        return "Untitled session"
    }

    var isRunning: Bool {
        guard let busy = time?.busy else { return outcome == nil }
        if let idle = time?.idle { return busy > idle }
        return true
    }

    var statusLabel: String {
        if isRunning { return "Running" }
        return outcome ?? "Idle"
    }

    var updatedDate: Date? {
        if let ms = time?.updated ?? time?.created {
            return Date(timeIntervalSince1970: ms / 1000.0)
        }
        return nil
    }
}

struct PermissionRequest: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let sessionID: String
    let action: String
    let resources: [String]
    let message: String?
    let save: [String]?
}

struct SessionListResponse: Codable, Sendable {
    let data: [OCSession]
}

struct PermissionListResponse: Codable, Sendable {
    let data: [PermissionRequest]
}

enum OpenCodeError: LocalizedError {
    case invalidURL
    case unauthorized
    case http(Int, String)
    case decoding(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid server URL"
        case .unauthorized: return "Wrong password"
        case .http(let code, let message): return "Server error \(code): \(message.prefix(120))"
        case .decoding(let detail): return "Unexpected reply: \(detail)"
        }
    }
}

final class OpenCodeClient: @unchecked Sendable {
    let baseURL: URL
    let password: String

    init(config: ServerConfig) throws {
        let raw = config.trimmedURL
        guard let url = URL(string: raw),
              let scheme = url.scheme?.lowercased(),
              (scheme == "http" || scheme == "https"),
              url.host != nil else {
            throw OpenCodeError.invalidURL
        }
        self.baseURL = url
        self.password = config.password
    }

    private func makeRequest(path: String, method: String = "GET", body: Data? = nil) throws -> URLRequest {
        let normalized = baseURL.absoluteString.hasSuffix("/") ? baseURL : URL(string: baseURL.absoluteString + "/")!
        let relative = path.hasPrefix("/") ? String(path.dropFirst()) : path
        guard let url = URL(string: relative, relativeTo: normalized) else { throw OpenCodeError.invalidURL }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = 20
        let token = Data("opencode:\(password)".utf8).base64EncodedString()
        request.setValue("Basic \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        return request
    }

    private func rawData(path: String, method: String = "GET", body: Data? = nil) async throws -> Data {
        let request = try makeRequest(path: path, method: method, body: body)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw OpenCodeError.http(0, "No HTTP response")
        }
        guard (200..<300).contains(http.statusCode) else {
            if http.statusCode == 401 { throw OpenCodeError.unauthorized }
            throw OpenCodeError.http(http.statusCode, String(data: data, encoding: .utf8) ?? "")
        }
        return data
    }

    private func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            throw OpenCodeError.decoding(error.localizedDescription)
        }
    }

    private func encodePath(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? value
    }

    func serverInfo() async throws -> ServerInfo {
        let data = try await rawData(path: "/api/info")
        return try decode(ServerInfo.self, from: data)
    }

    func sessions(limit: Int = 25) async throws -> [OCSession] {
        let data = try await rawData(path: "/api/session?limit=\(limit)&order=desc&parentID=null&archived=false")
        return try decode(SessionListResponse.self, from: data).data
    }

    func permissions(sessionID: String) async throws -> [PermissionRequest] {
        let data = try await rawData(path: "/api/session/\(encodePath(sessionID))/permission")
        return try decode(PermissionListResponse.self, from: data).data
    }

    func reply(sessionID: String, requestID: String, decision: String) async throws {
        let body = try JSONSerialization.data(withJSONObject: ["decision": decision])
        _ = try await rawData(
            path: "/api/session/\(encodePath(sessionID))/permission/\(encodePath(requestID))/reply",
            method: "POST",
            body: body
        )
    }

    func prompt(sessionID: String, text: String) async throws {
        let body = try JSONSerialization.data(withJSONObject: ["text": text])
        _ = try await rawData(
            path: "/api/session/\(encodePath(sessionID))/prompt",
            method: "POST",
            body: body
        )
    }
}
