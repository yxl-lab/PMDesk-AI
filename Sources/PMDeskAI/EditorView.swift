import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// A sheet's interactive-dismiss guard does not cover Quit or system logout.
@MainActor
final class EditorQuitGuard: NSObject, NSApplicationDelegate {
    static var unsaved: [UUID: Bool] = [:]

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard let zh = Self.unsaved.values.first else { return .terminateNow }
        let alert = NSAlert()
        let name = Brand.name
        alert.messageText = zh ? "放弃更改并退出「\(name)」？" : "Discard your changes and quit \(name)?"
        alert.informativeText =
            zh ? "记录尚未保存。继续编辑即可返回并保存。" : "Your changes haven’t been saved. Keep editing to go back and save them."
        alert.addButton(withTitle: zh ? "继续编辑" : "Keep Editing")
        alert.addButton(withTitle: zh ? "放弃并退出" : "Discard and Quit").hasDestructiveAction = true
        return alert.runModal() == .alertSecondButtonReturn ? .terminateNow : .terminateCancel
    }
}

@MainActor
struct EditorView: View {
    let item: Item
    @ObservedObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var draft: Item
    @State private var tags: String
    @State private var figures: EditorFigures
    @StateObject private var commands = EditorCommands()
    @State private var preview: Bool
    @State private var inspector = true
    @State private var history = false
    @State private var assistant = false
    @State private var prompt: Prompt?
    @FocusState private var titleFocused: Bool

    private enum Prompt {
        case discard, delete
        case saveAndOpen(UUID)
        case error(String)
    }

    private enum Navigation {
        case open(UUID)
        case create(Kind, Item)
        case breakdown(Item)
    }

    init(item: Item, store: Store) {
        self.item = item
        self.store = store
        _draft = State(initialValue: item)
        _tags = State(initialValue: item.tags.joined(separator: ", "))
        _figures = State(initialValue: EditorFigures(item, locale: store.locale))
        let reading = [.spec, .design].contains(item.kind) && store.items.contains { $0.id == item.id }
        _preview = State(initialValue: reading && !item.body.trimmed.isEmpty)
    }

    private var zh: Bool { store.zh }
    private var isNew: Bool { !store.items.contains { $0.id == item.id } }
    private var prepared: Item? {
        guard !draft.title.trimmed.isEmpty, var result = figures.applying(to: draft) else { return nil }
        if tags == item.tags.joined(separator: ", ") { return result }
        var seen = Set<String>()
        result.tags = tags.split { $0 == "," || $0 == "，" }
            .map { String($0).trimmed }
            .filter { !$0.isEmpty && seen.insert($0).inserted }
        return result
    }
    private var changed: Bool {
        // An AI draft passed in by the app has no persisted source to return to.
        if isNew && !item.body.trimmed.isEmpty && item.links.isEmpty { return true }
        var initial = EditorFigures(item, locale: figures.locale)
        initial.date = figures.date
        return draft != item || tags != item.tags.joined(separator: ", ") || initial != figures
    }
    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            HStack(spacing: 0) {
                writingArea
                if inspector {
                    Divider()
                    EditorInspector(
                        draft: $draft, tags: $tags, figures: $figures, zh: zh, items: store.items,
                        open: open, create: create, canSave: prepared != nil
                    )
                    .frame(width: 275)
                }
            }
            Divider()
            footer
        }
        .frame(
            width: min(944, (NSScreen.main?.visibleFrame.width ?? 1080) - 72),
            height: min(648, (NSScreen.main?.visibleFrame.height ?? 770) - 84)
        )
        .background(Color.paper)
        .tint(Color.accentInk)
        .interactiveDismissDisabled(changed)
        .onAppear { titleFocused = draft.title.isEmpty }
        .onChange(of: changed, initial: true) {
            EditorQuitGuard.unsaved[item.id] = changed ? zh : nil
        }
        .onDisappear { EditorQuitGuard.unsaved[item.id] = nil }
        .sheet(isPresented: $assistant) {
            AIAssistantView(zh: zh, context: assistantContext, onInsert: append).tint(Color.brandBlue)
        }
        .sheet(isPresented: $history) {
            EditorHistory(revisions: draft.revisions, zh: zh) { revision in
                draft.title = revision.title
                draft.body = revision.body
                preview = true
            }
        }
        .alert(
            promptTitle, isPresented: Binding(get: { prompt != nil }, set: { if !$0 { prompt = nil } }),
            presenting: prompt
        ) { value in
            promptButtons(value)
        } message: { value in
            switch value {
            case .delete:
                Text(
                    zh
                        ? "将删除版本历史并解除全部关联。此操作无法撤销。"
                        : "This also removes its history and links. You can’t undo this action.")
            case .discard: Text(zh ? "当前更改尚未保存。" : "Your edits haven’t been saved.")
            case .saveAndOpen: Text(zh ? "先保存当前记录，再打开关联记录。" : "Your changes will be saved before you leave.")
            case .error(let message): Text(message)
            }
        }
    }

    private var header: some View {
        HStack(spacing: 16) {
            Label(draft.kind.single(zh), systemImage: draft.kind.icon)
                .font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.accentInk)
            Button {
                draft.pinned.toggle()
            } label: {
                Label(
                    draft.pinned ? (zh ? "取消置顶" : "Unpin") : (zh ? "置顶" : "Pin"),
                    systemImage: draft.pinned ? "pin.fill" : "pin"
                )
                .labelStyle(.iconOnly)
                .foregroundStyle(draft.pinned ? Color.accentInk : Color.secondary)
            }
            .help(zh ? "在今日工作台置顶" : "Pin to Today")
            Spacer()
            if draft.kind == .spec {
                Button {
                    if let value = prepared { save(then: .breakdown(value)) }
                } label: {
                    Label(zh ? "拆分任务" : "Plan tasks", systemImage: "checklist")
                }.disabled(prepared == nil).help(
                    zh ? "保存文档并预览任务清单" : "Save this spec and review tasks before adding them")
            }
            Button {
                assistant = true
            } label: {
                Label(zh ? "产品助手" : "Ask AI", systemImage: "sparkles").foregroundStyle(Color.accentInk)
            }
            Button {
                history = true
            } label: {
                Label(zh ? "版本历史" : "History", systemImage: "clock.arrow.circlepath")
            }
            .disabled(draft.revisions.isEmpty)
            .help(zh ? "保存修改后可查看之前的标题和正文" : "Previous titles and text appear after you save edits")
            Button {
                export()
            } label: {
                Label(zh ? "导出" : "Export", systemImage: "square.and.arrow.up")
            }.help(zh ? "导出为 Markdown 文件" : "Export Markdown")
            Divider().frame(height: 16)
            Button {
                inspector.toggle()
            } label: {
                Label(zh ? "显示或隐藏详情" : "Toggle details", systemImage: "sidebar.right")
                    .labelStyle(.iconOnly).foregroundStyle(inspector ? Color.accentInk : Color.secondary)
            }
            .help(zh ? "显示或隐藏详情" : "Toggle details")
        }
        .buttonStyle(.plain)
        .font(.system(size: 13, weight: .medium))
        .padding(.horizontal, 21).frame(height: 48)
    }

    private var writingArea: some View {
        VStack(alignment: .leading, spacing: 0) {
            TextField(zh ? "输入标题" : "Untitled", text: $draft.title, axis: .vertical)
                .lineLimit(1...3).textFieldStyle(.plain)
                .font(.system(size: 23, weight: .semibold))
                .focused($titleFocused).accessibilityLabel(zh ? "标题" : "Title")
                .padding(.horizontal, 25).padding(.top, 21)
            HStack(spacing: 12) {
                Picker(zh ? "查看方式" : "View", selection: $preview) {
                    Text(zh ? "编辑" : "Write").tag(false)
                    Text(draft.kind == .design ? (zh ? "流程图" : "Flow") : (zh ? "预览" : "Preview")).tag(true)
                }.labelsHidden().pickerStyle(.segmented).fixedSize()
                if !preview && draft.kind != .design {
                    Divider().frame(height: 16)
                    tools
                }
                Spacer(minLength: 0)
                templates
            }
            .padding(.horizontal, 23).padding(.vertical, 14)
            Divider().padding(.horizontal, 24)
            ZStack(alignment: .topLeading) {
                if preview {
                    if draft.kind == .design {
                        EditorFlow(text: draft.body, zh: zh)
                    } else {
                        EditorPreview(text: draft.body)
                    }
                } else {
                    MarkdownInput(
                        text: $draft.body, commands: commands, accessibilityLabel: zh ? "正文" : "Document body")
                }
                if draft.body.isEmpty {
                    Text(placeholder).foregroundStyle(.tertiary).font(.system(size: 14))
                        .padding(.horizontal, 25).padding(.vertical, 16).allowsHitTesting(false)
                }
            }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    private var placeholder: String {
        if draft.kind == .design {
            return zh ? "每行输入一个步骤，切换到流程图查看。" : "Enter one step per line, then choose Flow to see the path."
        }
        return zh ? "从这里开始写，或从模板插入内容。支持 Markdown。" : "Write in Markdown or insert a template to get started."
    }

    @ViewBuilder private var tools: some View {
        Group {
            tool("textformat.size.larger", zh ? "标题" : "Heading", "## ", "")
            tool("bold", zh ? "加粗" : "Bold", "**", "**").keyboardShortcut("b")
            tool("italic", zh ? "斜体" : "Italic", "*", "*").keyboardShortcut("i")
            tool("list.bullet", zh ? "项目符号" : "Bullets", "- ", "")
            tool("checklist", zh ? "检查项" : "Checklist", "- [ ] ", "")
            tool("link", zh ? "链接" : "Link", "[", "](https://)")
        }.buttonStyle(.plain).foregroundStyle(.secondary)
    }

    private func tool(_ icon: String, _ label: String, _ prefix: String, _ suffix: String) -> some View {
        Button {
            commands.wrap(prefix, suffix, sample: label)
        } label: {
            Label(label, systemImage: icon).labelStyle(.iconOnly).frame(minWidth: 13)
        }.help(label)
    }

    private var templates: some View {
        Menu {
            ForEach([zh, !zh], id: \.self) { language in
                Section(language ? "简体中文" : "English") {
                    let entries = Templates.entries(for: draft.kind, zh: language)
                    ForEach(entries.indices, id: \.self) { index in
                        Button(entries[index].name) { append(entries[index].body) }
                    }
                }
            }
        } label: {
            Label(zh ? "插入模板" : "Templates", systemImage: "doc.badge.plus")
        }
        .menuStyle(.borderlessButton).fixedSize()
        .help(zh ? "将模板追加到正文末尾" : "Append a template to the end")
    }

    private var footer: some View {
        HStack(spacing: 15) {
            if !isNew {
                Button(role: .destructive) {
                    prompt = .delete
                } label: {
                    Label(zh ? "删除" : "Delete", systemImage: "trash").foregroundStyle(.secondary)
                }.buttonStyle(.plain)
                Divider().frame(height: 14)
            }
            Group {
                if draft.title.trimmed.isEmpty {
                    Text(zh ? "填写标题后即可保存" : "Add a title to save")
                } else if prepared == nil {
                    Button(zh ? "请检查详情中的数值" : "Check the numbers in Details") { inspector = true }
                        .buttonStyle(.plain).foregroundStyle(.red)
                } else if changed {
                    Label(zh ? "更改尚未保存" : "Unsaved changes", systemImage: "circle.fill")
                } else {
                    Text(zh ? "共 \(draft.body.count) 字符" : "\(draft.body.count) characters")
                }
            }.font(.caption).foregroundStyle(.secondary)
            Spacer()
            Button(zh ? "取消" : "Cancel") {
                if changed { prompt = .discard } else { closeEditor() }
            }.keyboardShortcut(.cancelAction)
            Button(zh ? "保存" : "Save") { save() }
                .buttonStyle(.borderedProminent).tint(Color.brandBlue).keyboardShortcut("s", modifiers: .command)
                .disabled(prepared == nil)
                .help(zh ? "保存并关闭 ⌘S" : "Save and close ⌘S")
        }.controlSize(.large).padding(.horizontal, 20).frame(height: 57)
            .background(Color.secondary.opacity(0.035))
    }

    private var promptTitle: String {
        switch prompt {
        case .delete: return zh ? "删除这条记录？" : "Delete this item?"
        case .discard: return zh ? "放弃更改？" : "Discard your changes?"
        case .saveAndOpen: return zh ? "保存并打开关联记录？" : "Save and open related item?"
        case .error: return zh ? "操作失败" : "Couldn’t complete the action"
        case nil: return ""
        }
    }

    @ViewBuilder private func promptButtons(_ value: Prompt) -> some View {
        switch value {
        case .delete:
            Button(zh ? "删除" : "Delete", role: .destructive) {
                if store.delete(draft) { closeEditor() } else { showStoreError() }
            }
            Button(zh ? "取消" : "Cancel", role: .cancel) {}
        case .discard:
            Button(zh ? "放弃更改" : "Discard", role: .destructive) { closeEditor() }
            Button(zh ? "继续编辑" : "Keep editing", role: .cancel) {}
        case .saveAndOpen(let id):
            Button(zh ? "保存并打开" : "Save and open") { save(then: .open(id)) }.disabled(prepared == nil)
            Button(zh ? "继续编辑" : "Keep editing", role: .cancel) {}
        case .error:
            Button(zh ? "好" : "OK", role: .cancel) {}
        }
    }

    private var assistantContext: String {
        var text = (draft.title.trimmed.isEmpty ? "" : "# " + draft.title + "\n") + draft.body
        let record = prepared ?? draft
        if record.kind == .metric {
            text += "\n\n" + (zh ? "目标值 " : "Target ") + String(record.target) + record.unit
            for reading in record.readings {
                text +=
                    "\n" + reading.date.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
                    + " " + String(reading.value) + record.unit
            }
        }
        return text
    }

    private func append(_ addition: String) {
        if !preview, commands.textView != nil {
            commands.append(addition)
        } else {
            draft.body += (draft.body.isEmpty ? "" : "\n\n") + addition
        }
    }

    private func export() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        let name = draft.title.trimmed.replacingOccurrences(of: "/", with: "-").replacingOccurrences(of: ":", with: "-")
        panel.nameFieldStringValue = (name.isEmpty ? draft.kind.single(zh) : String(name.prefix(60))) + ".md"
        let markdown = "# " + draft.title + "\n\n" + draft.body + "\n"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try markdown.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            prompt = .error(error.localizedDescription)
        }
    }

    // SwiftUI may keep a dismissed sheet alive until the next presentation.
    private func closeEditor() {
        EditorQuitGuard.unsaved[item.id] = nil
        dismiss()
    }

    private func save(then navigation: Navigation? = nil) {
        guard let value = prepared else { return }
        if isNew || changed {
            guard store.save(value) else {
                showStoreError()
                return
            }
        }
        if let navigation {
            followLink(navigation)
        } else {
            if isNew {
                store.notify((zh ? "已保存至" : "Saved to ") + value.kind.name(zh))
            }
            closeEditor()
        }
    }

    private func showStoreError() {
        let message = store.error ?? (zh ? "请稍后重试。" : "Try again in a moment.")
        store.error = nil
        DispatchQueue.main.async { prompt = .error(message) }
    }

    private func create(_ kind: Kind) {
        guard let value = prepared else { return }
        save(then: .create(kind, value))
    }

    private func open(_ id: UUID) {
        if changed || isNew { prompt = .saveAndOpen(id) } else { followLink(.open(id)) }
    }

    private func followLink(_ navigation: Navigation) {
        EditorQuitGuard.unsaved[item.id] = nil
        store.afterDismiss {
            switch navigation {
            case .breakdown(let value): store.panel = .breakdown(value)
            case .open(let id): store.open(id: id)
            case .create(let kind, let parent): store.create(kind, from: parent)
            }
        }
    }
}
