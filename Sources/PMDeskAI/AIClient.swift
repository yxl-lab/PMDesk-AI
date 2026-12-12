import Foundation
import Security

enum AIOutput: String, Codable, CaseIterable {
    case app, english, chinese

    func title(_ zh: Bool) -> String {
        switch self {
        case .app: return zh ? "跟随界面语言" : "Match app language"
        case .english: return "English"
        case .chinese: return "简体中文"
        }
    }

    func usesChinese(_ zh: Bool) -> Bool { self == .chinese || (self == .app && zh) }
}

enum AIProfile: String, CaseIterable {
    case ollama = "Ollama"
    case openAI = "OpenAI"
    case deepSeek = "DeepSeek"

    var settings: AIConfiguration {
        switch self {
        case .ollama: return AIConfiguration(endpoint: "http://localhost:11434/v1/chat/completions", model: "qwen3:8b")
        case .openAI:
            return AIConfiguration(endpoint: "https://api.openai.com/v1/chat/completions", model: "gpt-5-mini")
        case .deepSeek:
            return AIConfiguration(endpoint: "https://api.deepseek.com/chat/completions", model: "deepseek-flash")
        }
    }
}

struct AIConfiguration: Codable, Equatable, Sendable {
    var endpoint: String
    var model: String
    var output: AIOutput = .app

    // Preserve the v1.1 preference domain and the saved endpoint when upgrading.
    static let preference = "roadsprig.ai.configuration.v1"

    static func saved(in defaults: UserDefaults = .standard) -> Self? {
        guard let data = defaults.data(forKey: preference) else { return nil }
        return try? JSONDecoder().decode(Self.self, from: data)
    }

    func save(in defaults: UserDefaults = .standard) throws {
        _ = try address()
        defaults.set(try JSONEncoder().encode(self), forKey: Self.preference)
    }

    func address() throws -> URL {
        guard
            let url = URL(
                string: endpoint.trimmingCharacters(in: .whitespacesAndNewlines),
                encodingInvalidCharacters: false),
            let host = url.host(), !host.isEmpty, url.user() == nil, url.password() == nil,
            url.query() == nil, url.fragment() == nil,
            url.scheme == "https" || (url.scheme == "http" && Self.isLoopback(url)),
            url.path.hasSuffix("/chat/completions")
        else { throw AIError.endpoint }
        guard !model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw AIError.model }
        return url
    }

    static func isLoopback(_ url: URL) -> Bool {
        ["localhost", "127.0.0.1", "[::1]", "::1"].contains(url.host()?.lowercased())
    }
}

enum AIError: Error, Equatable {
    case endpoint, model, key, keychain, invalidResponse, network, timeout
    case http(Int)

    static func message(_ error: Error, zh: Bool) -> String {
        switch error as? Self ?? .network {
        case .endpoint:
            return zh
                ? "请填写以 /chat/completions 结尾的 HTTPS 地址，不含参数或登录信息。仅本机可用 HTTP。"
                : "Use an HTTPS URL ending in /chat/completions with no credentials or query. HTTP is limited to loopback."
        case .model:
            return zh ? "请填写服务商提供的模型名称。" : "Enter your provider’s model ID."
        case .key:
            return zh ? "请检查此地址的 API 密钥。" : "Check the API key for this endpoint."
        case .keychain:
            return zh ? "请解锁钥匙串，允许「\(Brand.name)」访问密钥。" : "Unlock Keychain and allow \(Brand.name) to access the key."
        case .invalidResponse:
            return zh
                ? "未收到有效文本，请检查接口是否兼容 Chat Completions。"
                : "No usable text returned. Check Chat Completions compatibility."
        case .network:
            return zh ? "连接失败，请检查网络、接口地址或本机服务。" : "Couldn’t connect. Check the address, network or local server."
        case .timeout:
            return zh ? "请求超时，请稍后重试或缩短输入。" : "The request timed out. Try shorter notes or retry later."
        case .http(let code):
            switch code {
            case 300..<400: return zh ? "已拒绝重定向。请填写最终接口地址。" : "Redirect blocked. Use the final endpoint URL."
            case 401, 403: return zh ? "鉴权失败，请检查密钥与模型权限。" : "Access denied. Check the key and model permissions."
            case 400, 404, 422: return zh ? "请检查接口、模型名称和输入长度。" : "Check the endpoint, model ID and input length."
            case 429: return zh ? "已达到调用上限，请检查额度或稍后再试。" : "Rate limit reached. Check your quota or try again later."
            default: return zh ? "服务返回错误（HTTP \(code)）。" : "The server returned HTTP \(code)."
            }
        }
    }
}

// Keychain calls can block while the system requests permission. Keep them off the UI actor.
actor AIKeys {
    static let shared = AIKeys()

    // The service and full endpoint identify existing secrets independently of the display name.
    static func query(_ url: URL) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "Roadsprig AI",
            kSecAttrAccount as String: url.absoluteString,
        ]
    }

    func read(_ url: URL) throws -> String {
        var search = Self.query(url)
        search[kSecReturnData as String] = true
        var item: CFTypeRef?
        let status = SecItemCopyMatching(search as CFDictionary, &item)
        if status == errSecItemNotFound { return "" }
        guard status == errSecSuccess, let data = item as? Data, let value = String(data: data, encoding: .utf8)
        else { throw AIError.keychain }
        return value
    }

    func store(_ value: String, for url: URL) throws {
        let match = Self.query(url)
        let changes = [kSecValueData as String: Data(value.utf8)]
        var status = SecItemUpdate(match as CFDictionary, changes as CFDictionary)
        if status == errSecItemNotFound {
            status = SecItemAdd(match.merging(changes) { _, new in new } as CFDictionary, nil)
        }
        guard status == errSecSuccess else { throw AIError.keychain }
    }

    func remove(_ url: URL) throws {
        let status = SecItemDelete(Self.query(url) as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else { throw AIError.keychain }
    }
}

struct AIMessage: Codable, Equatable, Sendable {
    let role: String
    let content: String

    static let probe = [AIMessage(role: "user", content: "Reply with OK.")]
}

enum AIClient {
    private struct Request: Encodable {
        let model: String
        let messages: [AIMessage]
        let stream = false
    }

    private struct Response: Decodable {
        struct Choice: Decodable {
            struct Message: Decodable { let content: String }
            let message: Message
        }
        let choices: [Choice]
    }

    private final class NoRedirects: NSObject, URLSessionTaskDelegate {
        func urlSession(
            _ session: URLSession, task: URLSessionTask,
            willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest,
            completionHandler: @escaping (URLRequest?) -> Void
        ) {
            completionHandler(nil)
        }
    }

    static func checkKey(_ key: String, for url: URL) throws {
        guard !key.isEmpty || AIConfiguration.isLoopback(url),
            key.utf8.allSatisfy({ 33...126 ~= $0 })
        else { throw AIError.key }
    }

    static func send(
        _ messages: [AIMessage], using configuration: AIConfiguration,
        keyOverride: String? = nil
    ) async throws -> String {
        let url = try configuration.address()
        let key: String
        if let keyOverride { key = keyOverride } else { key = try await AIKeys.shared.read(url) }
        try checkKey(key, for: url)
        try Task.checkCancellation()

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if !key.isEmpty { request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization") }
        let body = Request(
            model: configuration.model.trimmingCharacters(in: .whitespacesAndNewlines), messages: messages)
        request.httpBody = try JSONEncoder().encode(body)

        let options = URLSessionConfiguration.ephemeral
        options.timeoutIntervalForRequest = 120
        options.timeoutIntervalForResource = 180
        options.urlCache = nil
        options.httpCookieStorage = nil
        options.urlCredentialStorage = nil
        let session = URLSession(configuration: options, delegate: NoRedirects(), delegateQueue: nil)
        defer { session.invalidateAndCancel() }

        do {
            let (data, response) = try await session.data(for: request)
            try Task.checkCancellation()
            guard let http = response as? HTTPURLResponse else { throw AIError.invalidResponse }
            guard 200..<300 ~= http.statusCode else { throw AIError.http(http.statusCode) }
            guard let message = try? JSONDecoder().decode(Response.self, from: data).choices.first?.message.content,
                !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            else { throw AIError.invalidResponse }
            return message
        } catch let error as URLError where error.code == .timedOut {
            throw AIError.timeout
        }
    }
}
