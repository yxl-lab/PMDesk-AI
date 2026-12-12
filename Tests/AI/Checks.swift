import Foundation
import Security

@main
struct AIChecks {
    private static var count = 0

    private static func check(_ condition: Bool, _ description: String) {
        guard condition else { fatalError("FAILED: " + description) }
        count += 1
    }

    static func main() async throws {
        for profile in AIProfile.allCases {
            let config = profile.settings
            check(try config.address().absoluteString == config.endpoint, profile.rawValue)
        }
        for address in [
            "http://example.com/chat/completions", "http://localhost.evil.test/chat/completions",
            "https://user:password@example.org/chat/completions", "https://example.org/chat/completions?key=x",
            "https://example.org/chat/completions#fragment", "ftp://localhost/chat/completions",
            "https://example.org/v1", "",
        ] {
            check((try? AIConfiguration(endpoint: address, model: "test").address()) == nil, "reject " + address)
        }
        let cloud = try AIProfile.openAI.settings.address()
        do {
            try AIClient.checkKey("", for: cloud)
            fatalError("no key")
        } catch { check(error as? AIError == .key, "cloud key required") }
        do {
            try AIClient.checkKey("key\nline", for: cloud)
            fatalError("invalid key")
        } catch { check(error as? AIError == .key, "header characters") }

        let suite = "PMDeskAI.AITests." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        check(AIConfiguration.saved(in: defaults) == nil, "opt-in")
        // The old preference payload and Keychain identity must survive the rename. Constructing a
        // lookup dictionary here does not call SecItemCopyMatching or touch any user's credentials.
        let oldConfig =
            #"{"endpoint":"https://model.example.org/lab/v1/chat/completions","model":"fixture","output":"chinese"}"#
        defaults.set(Data(oldConfig.utf8), forKey: "roadsprig.ai.configuration.v1")
        guard let restored = AIConfiguration.saved(in: defaults) else { fatalError("Missing v1.1 model settings") }
        let restoredURL = try restored.address()
        check(restored.model == "fixture" && restored.output == .chinese, "v1.1 model and independent output")
        let query = AIKeys.query(restoredURL)
        check(query[kSecClass as String] as? String == kSecClassGenericPassword as String, "v1.1 key class")
        check(query[kSecAttrService as String] as? String == "Roadsprig AI", "v1.1 Keychain service")
        check(
            query[kSecAttrAccount as String] as? String == "https://model.example.org/lab/v1/chat/completions",
            "v1.1 keys remain scoped to the full endpoint")
        check(AIError.message(AIError.keychain, zh: true).contains("PMDesk AI"), "localized key access guidance")
        check(AIError.message(AIError.keychain, zh: false).contains("PMDesk AI"), "English key access guidance")
        var saved = AIProfile.deepSeek.settings
        saved.output = .english
        try saved.save(in: defaults)
        check(AIConfiguration.saved(in: defaults) == saved, "save and reload")
        check(!saved.output.usesChinese(true), "independent output")
        check(AIOutput.chinese.usesChinese(false), "Chinese from English UI")
        for template in AIWritingTask.allCases {
            check(template.prompt(true) != template.prompt(false), "localized template")
        }

        let url = "http://127.0.0.1:" + CommandLine.arguments[1] + "/v1/chat/completions"
        func settings(_ model: String) -> AIConfiguration { AIConfiguration(endpoint: url, model: model) }
        let messages = AIWritingTask.messages(prompt: "Outline scope", notes: "已脱敏\nNotes for the brief", zh: false)
        let answer = try await AIClient.send(messages, using: settings("review"), keyOverride: "test-placeholder")
        check(answer == "OK ✓", "precise reviewed body, model, authorization and Unicode")
        let ping = try await AIClient.send(AIMessage.probe, using: settings("probe"), keyOverride: "")
        check(ping == "OK ✓", "no context or bearer on local probe")

        for (model, expected) in [
            ("limited", AIError.http(429)), ("denied", .http(401)), ("redirect", .http(307)),
            ("empty", .invalidResponse), ("invalid", .invalidResponse),
        ] {
            do {
                _ = try await AIClient.send(messages, using: settings(model), keyOverride: "")
                fatalError("expected failure for " + model)
            } catch {
                check(error as? AIError == expected, "error mapping for " + model)
                check(!AIError.message(error, zh: false).contains("Private diagnostics"), "redact server errors")
                check(AIError.message(error, zh: true) != AIError.message(error, zh: false), "localized failure")
            }
        }
        let slow = settings("slow")
        let request = Task { try await AIClient.send(messages, using: slow, keyOverride: "") }
        try await Task.sleep(nanoseconds: 150_000_000)
        request.cancel()
        do {
            _ = try await request.value
            fatalError("cancel ignored")
        } catch {
            check(error is CancellationError || (error as? URLError)?.code == .cancelled, "in-flight cancellation")
        }
        print("AI checks passed (\(count))")
    }
}
