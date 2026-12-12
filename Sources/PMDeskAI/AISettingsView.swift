import SwiftUI

struct AISettingsView: View {
    let zh: Bool
    var onSave: ((AIConfiguration) -> Void)? = nil

    @State private var configuration = AIConfiguration.saved() ?? AIProfile.ollama.settings
    @State private var newKey = ""
    @State private var feedback = ""
    @State private var failed = false
    @State private var work: Task<Void, Never>?
    @State private var testing = false
    @State private var confirmRemoval = false

    private enum Action { case test, save, remove }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(zh ? "AI 模型" : "AI model", systemImage: "sparkles").font(.headline)
            Text(
                zh
                    ? "使用自己的 API 密钥或本机模型。「\(Brand.name)」仅在你测试连接或发送素材时访问该服务。"
                    : "Use your own key or a local model. \(Brand.name) contacts the service only when you test or send."
            )
            .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)

            fields.disabled(work != nil)
            HStack {
                Button(zh ? "移除密钥…" : "Remove key…", role: .destructive) { confirmRemoval = true }
                    .disabled(work != nil)
                Spacer()
                if work != nil {
                    ProgressView().controlSize(.small)
                    if testing {
                        Button(zh ? "停止" : "Stop") { stop() }
                    }
                } else {
                    Button(zh ? "测试连接" : "Test connection") { run(.test) }
                    Button(zh ? "保存模型设置" : "Save model") { run(.save) }
                        .buttonStyle(.borderedProminent)
                }
            }
            Text(
                zh
                    ? "测试只会发送“Reply with OK.”，服务商可能计费。"
                    : "A test sends only “Reply with OK.” Provider charges may apply."
            )
            .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            if !feedback.isEmpty {
                Label(feedback, systemImage: failed ? "exclamationmark.circle" : "checkmark.circle")
                    .font(.callout).foregroundStyle(failed ? Color.red : Color.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onChange(of: configuration.endpoint) { newKey = "" }
        .onChange(of: configuration) { feedback = "" }
        .onDisappear { stop() }
        .alert(zh ? "从钥匙串移除此地址的密钥？" : "Remove this endpoint’s key from Keychain?", isPresented: $confirmRemoval) {
            Button(zh ? "取消" : "Cancel", role: .cancel) {}
            Button(zh ? "移除" : "Remove", role: .destructive) { run(.remove) }
        } message: {
            Text(configuration.endpoint)
        }
    }

    private var fields: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text(zh ? "快速填入" : "Presets").foregroundStyle(.secondary)
                ForEach(AIProfile.allCases, id: \.self) { profile in
                    Button(profile.rawValue) {
                        var preset = profile.settings
                        preset.output = configuration.output
                        configuration = preset
                    }
                }
            }
            Text(zh ? "接口地址 · 兼容 Chat Completions" : "Chat Completions endpoint").fontWeight(.medium)
            TextField("https://…/v1/chat/completions", text: $configuration.endpoint)
                .accessibilityLabel(zh ? "接口地址" : "Endpoint URL")
            HStack {
                VStack(alignment: .leading) {
                    Text(zh ? "模型名称" : "Model ID").fontWeight(.medium)
                    TextField(zh ? "模型名称" : "Model ID", text: $configuration.model)
                }
                VStack(alignment: .leading) {
                    Text(zh ? "默认输出语言" : "Default output").fontWeight(.medium)
                    Picker(zh ? "默认输出语言" : "Default output", selection: $configuration.output) {
                        ForEach(AIOutput.allCases, id: \.self) { output in Text(output.title(zh)).tag(output) }
                    }.labelsHidden().frame(width: 172)
                }
            }
            Text(zh ? "API 密钥" : "API key").fontWeight(.medium)
            SecureField(
                zh ? "留空沿用此地址的密钥，本机可不填" : "Leave blank to reuse this endpoint’s key. Optional locally.",
                text: Binding(
                    get: { newKey },
                    set: {
                        newKey = $0
                        feedback = ""
                    })
            )
            .accessibilityLabel(zh ? "API 密钥" : "API key")
            Text(
                zh
                    ? "密钥按接口地址单独保存在 macOS 钥匙串中。更改地址会清空未保存的密钥。"
                    : "Keys are stored per endpoint in macOS Keychain. Changing the URL clears an unsaved key."
            )
            .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }.textFieldStyle(.roundedBorder)
    }

    private func stop() {
        work?.cancel()
        work = nil
    }

    private func run(_ action: Action) {
        failed = false
        feedback = ""
        testing = action == .test
        let config = configuration
        let proposed = newKey.trimmingCharacters(in: .whitespacesAndNewlines)
        work = Task { @MainActor in
            defer { if !Task.isCancelled { work = nil } }
            do {
                let url = try config.address()
                switch action {
                case .test:
                    _ = try await AIClient.send(
                        AIMessage.probe, using: config,
                        keyOverride: proposed.isEmpty ? nil : proposed)
                    try Task.checkCancellation()
                    feedback = zh ? "已连接。点击保存以应用当前设置。" : "Connected. Save the model to use these settings."
                case .save:
                    if !proposed.isEmpty {
                        try AIClient.checkKey(proposed, for: url)
                        try await AIKeys.shared.store(proposed, for: url)
                    } else if !AIConfiguration.isLoopback(url) {
                        try AIClient.checkKey(try await AIKeys.shared.read(url), for: url)
                    }
                    try config.save()
                    newKey = ""
                    feedback = zh ? "已保存模型设置。" : "Model saved."
                    onSave?(config)
                case .remove:
                    try await AIKeys.shared.remove(url)
                    newKey = ""
                    feedback = zh ? "此地址已无保存的密钥。" : "No key saved for this endpoint."
                }
            } catch {
                if !Task.isCancelled {
                    feedback = AIError.message(error, zh: zh)
                    failed = true
                }
            }
        }
    }
}
