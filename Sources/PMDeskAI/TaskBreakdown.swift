import SwiftUI

/// Keep the source document untouched. Each candidate refers to its original
/// line so removing a duplicate never removes the first occurrence as well.
struct TaskBreakdown {
    struct Candidate: Identifiable {
        enum Status { case ready, existing, repeated }
        let id: Int
        let title: String
        let status: Status
    }

    let candidates: [Candidate]
    var ready: [Candidate] { candidates.filter { $0.status == .ready } }
    var skipped: Int { candidates.count - ready.count }

    init(text: String, items: [Item]) {
        let existing = Set(items.lazy.filter { $0.kind == .task }.map { $0.title.searchKey })
        var seen = Set<String>()
        candidates = Self.parse(text, manual: true).map { index, title in
            let key = title.searchKey
            let status: Candidate.Status
            if existing.contains(key) {
                status = .existing
            } else if !seen.insert(key).inserted {
                status = .repeated
            } else {
                status = .ready
            }
            return Candidate(id: index, title: title, status: status)
        }
    }

    static func suggestions(in source: Item) -> String {
        parse(source.body, manual: false).map { $0.1 }.joined(separator: "\n")
    }

    static func milestone(for source: Item, in items: [Item]) -> UUID? {
        let active = items.filter { $0.kind == .milestone && $0.stage != .done && source.links.contains($0.id) }
        return active.count == 1 ? active.first?.id : nil
    }

    func tasks(source: Item, milestone: UUID?, sprint: String, owner: String, due: Date?) -> [Item] {
        let links = [source.id] + (milestone.map { [$0] } ?? [])
        let tags = sprint.trimmed.isEmpty ? [] : [sprint.trimmed]
        return ready.map {
            Item(kind: .task, title: $0.title, owner: owner.trimmed, tags: tags, due: due, links: links)
        }
    }

    static func lines(_ text: String) -> [String] {
        text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).map(String.init)
    }

    private static func parse(_ text: String, manual: Bool) -> [(Int, String)] {
        var acceptance = false
        var fence: String?
        var result: [(Int, String)] = []
        for (index, line) in lines(text).enumerated() {
            var title = line.trimmed
            if let marker = fence {
                if title.hasPrefix(marker) { fence = nil }
                continue
            }
            if title.hasPrefix("```") || title.hasPrefix("~~~") {
                fence = String(title.prefix(3))
                continue
            }
            guard !title.isEmpty, !title.hasPrefix(">") else { continue }
            let marker = title.prefixMatch(of: #/^(?:[-*+•]\s+|\d+[.)]\s+|\d+、\s*)/#)
            let headingLike =
                title.hasPrefix("#") || title.hasSuffix("：") || title.hasSuffix(":")
                || (title.hasPrefix("**") && title.hasSuffix("**"))
            if marker == nil && headingLike && !title.hasPrefix("[") {
                let heading = title.trimmingCharacters(in: CharacterSet(charactersIn: "#* :：")).lowercased()
                let section =
                    [
                        "acceptance criteria", "acceptance tests", "definition of done",
                        "launch checklist", "task breakdown", "验收标准", "验收条件", "验收清单",
                        "验收口径", "埋点与验收", "任务拆解", "任务清单", "完成标准",
                    ]
                    .contains { heading.contains($0) } || ["tasks", "验收", "交付清单"].contains(heading)
                if title.hasPrefix("#") || section || !manual {
                    acceptance = section
                    continue
                }
            }
            if let marker { title = String(title[marker.range.upperBound...]).trimmed }
            if let box = title.prefixMatch(of: #/^\[([ xX✓✔])\]\s*/#) {
                guard box.1 == " " else { continue }
                title = String(title[box.range.upperBound...]).trimmed
            } else if title.hasPrefix("☐") {
                title = String(title.dropFirst()).trimmed
            } else if title.hasPrefix("☑") || title.hasPrefix("☒") {
                continue
            } else if !manual && !(acceptance && marker != nil) {
                continue
            }
            if !title.isEmpty { result.append((index, title)) }
        }
        return result
    }
}

@MainActor
struct TaskBreakdownView: View {
    @ObservedObject var store: Store
    let source: Item
    @Environment(\.dismiss) private var dismiss
    @State private var text: String
    @State private var milestone: UUID?
    @State private var sprint = ""
    @State private var owner = ""
    @State private var due: Date?
    @State private var problem: String?
    @FocusState private var writing: Bool

    init(store: Store, source: Item) {
        self.store = store
        self.source = source
        _text = State(initialValue: TaskBreakdown.suggestions(in: source))
        _milestone = State(initialValue: TaskBreakdown.milestone(for: source, in: store.items))
    }

    private var zh: Bool { store.zh }
    private var milestones: [Item] { store.items.filter { $0.kind == .milestone } }
    private var release: Item? { milestones.first { $0.id == milestone } }
    private var tags: [String] {
        Set(store.items.filter { $0.kind == .task }.flatMap(\.tags)).sorted()
    }

    var body: some View {
        let batch = TaskBreakdown(text: text, items: store.items)
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                Label(zh ? "从文档拆分任务" : "Create tasks from spec", systemImage: "checklist")
                    .font(.title2.bold()).foregroundStyle(Color.ink)
                Label(source.title, systemImage: source.kind.icon)
                    .font(.callout).foregroundStyle(Color.accentInk).lineLimit(1)
            }
            .padding(21).frame(maxWidth: .infinity, alignment: .leading)
            Divider()
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 11) {
                    input
                    preview(batch)
                }.padding(20)
                Divider()
                options.frame(width: 250).background(Color.mist)
            }
            Divider()
            HStack(spacing: 13) {
                Text(zh ? "原文保持不变" : "The spec stays unchanged")
                    .font(.callout).foregroundStyle(Color.dim)
                Spacer()
                Button(zh ? "取消" : "Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button(createTitle(batch.ready.count)) { submit(batch) }
                    .keyboardShortcut(.defaultAction).buttonStyle(.borderedProminent)
                    .tint(Color.brandBlue).disabled(batch.ready.isEmpty)
            }
            .padding(.horizontal, 20).frame(height: 60).controlSize(.large)
        }
        .background(Color.paper)
        .frame(width: 798, height: min(601, (NSScreen.main?.visibleFrame.height ?? 760) - 80))
        .onAppear { writing = text.isEmpty }
        .alert(
            zh ? "未能创建任务" : "Couldn’t create tasks",
            isPresented: Binding(get: { problem != nil }, set: { if !$0 { problem = nil } })
        ) {
            Button(zh ? "好" : "OK") { problem = nil }
        } message: {
            Text(problem ?? "")
        }
    }

    @ViewBuilder private var input: some View {
        HStack {
            Text(zh ? "任务标题" : "Task titles").font(.headline)
            Spacer()
            Button {
                if let contents = NSPasteboard.general.string(forType: .string), !contents.trimmed.isEmpty {
                    text += (text.isEmpty || text.hasSuffix("\n") ? "" : "\n") + contents
                }
                writing = true
            } label: {
                Label(zh ? "追加剪贴板内容" : "Append from clipboard", systemImage: "doc.on.clipboard")
                    .font(.callout).foregroundStyle(Color.accentInk)
            }.buttonStyle(.plain)
        }
        Text(
            zh
                ? "已提取未勾选的待办和验收标准中的列表项。每行一条，可直接修改、换行添加或粘贴清单。"
                : "Start with unchecked boxes and acceptance criteria. Edit one task per line or paste a list. Checked items are ignored."
        )
        .font(.callout).foregroundStyle(Color.dim).lineSpacing(2).fixedSize(horizontal: false, vertical: true)
        TextEditor(text: $text)
            .accessibilityLabel(zh ? "任务标题，每行一条" : "One task per line")
            .focused($writing).font(.body).lineSpacing(4).scrollContentBackground(.hidden)
            .padding(8).frame(minHeight: 85, maxHeight: 146)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(writing ? Color.accentInk : Color.hairline))
            .background(Color.mist.opacity(0.55), in: RoundedRectangle(cornerRadius: 8))
    }

    @ViewBuilder private func preview(_ batch: TaskBreakdown) -> some View {
        HStack {
            Text(zh ? "待创建 \(batch.ready.count) 项" : "\(batch.ready.count) ready").font(.headline)
            Spacer()
            if batch.skipped > 0 {
                Text(
                    zh
                        ? "跳过 \(batch.skipped) 条重复项"
                        : batch.skipped == 1 ? "1 duplicate skipped" : "\(batch.skipped) duplicates skipped"
                )
                .font(.callout).foregroundStyle(Color.amber)
            }
        }.padding(.top, 3)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(batch.candidates) { row in
                    HStack(alignment: .firstTextBaseline, spacing: 9) {
                        Image(systemName: row.status == .ready ? "circle" : "minus.circle")
                            .foregroundStyle(row.status == .ready ? Color.accentInk : Color.amber)
                        Text(row.title).lineLimit(2).help(row.title)
                            .foregroundStyle(row.status == .ready ? Color.ink : Color.dim)
                        Spacer()
                        if row.status != .ready {
                            Text(row.status == .existing ? (zh ? "已有任务" : "On board") : (zh ? "本次重复" : "Repeated"))
                                .font(.caption).foregroundStyle(Color.amber).fixedSize()
                        }
                        Button {
                            var lines = TaskBreakdown.lines(text)
                            guard lines.indices.contains(row.id) else { return }
                            lines.remove(at: row.id)
                            text = lines.joined(separator: "\n")
                        } label: {
                            Label(zh ? "移除这一行" : "Remove line", systemImage: "xmark")
                                .labelStyle(.iconOnly).font(.caption).foregroundStyle(Color.dim)
                        }.buttonStyle(.plain)
                    }.padding(.vertical, 9)
                    Divider()
                }
                if batch.candidates.isEmpty {
                    Text(zh ? "输入任务标题后，在这里核对创建清单。" : "Enter a task above to preview the list here.")
                        .foregroundStyle(Color.dim).padding(.top, 8)
                }
            }.frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var options: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                Text(zh ? "统一设置" : "Apply to all tasks").font(.headline)
                field(zh ? "关联里程碑" : "Milestone") {
                    Picker(zh ? "里程碑" : "Milestone", selection: $milestone) {
                        Text(zh ? "不关联里程碑" : "No milestone").tag(nil as UUID?)
                        ForEach(milestones) { item in
                            Text(item.stage == .done ? item.title + (zh ? "（已发布）" : " (released)") : item.title)
                                .tag(Optional(item.id))
                        }
                    }.labelsHidden().lineLimit(1)
                }
                field(zh ? "迭代标签" : "Sprint tag") {
                    HStack {
                        TextField(zh ? "例如，第 12 期" : "e.g. Cycle 12", text: $sprint)
                        if !tags.isEmpty {
                            Menu {
                                ForEach(tags, id: \.self) { tag in Button(tag) { sprint = tag } }
                            } label: {
                                Label(zh ? "已有标签" : "Existing tags", systemImage: "tag").labelStyle(.iconOnly)
                            }
                            .menuStyle(.borderlessButton).fixedSize()
                        }
                    }
                }
                field(zh ? "负责人" : "Owner") {
                    TextField(zh ? "未指定" : "Unassigned", text: $owner)
                }
                field(zh ? "截止日期" : "Due date") {
                    if due != nil {
                        HStack {
                            DatePicker(
                                zh ? "日期" : "Date", selection: Binding(get: { due ?? Date() }, set: { due = $0 }),
                                displayedComponents: .date
                            ).labelsHidden()
                            Button {
                                due = nil
                            } label: {
                                Label(zh ? "移除日期" : "Remove date", systemImage: "xmark.circle.fill")
                                    .labelStyle(.iconOnly).foregroundStyle(Color.dim)
                            }.buttonStyle(.plain)
                        }
                    } else {
                        Button {
                            due = release?.due ?? source.due ?? Date()
                        } label: {
                            Label(zh ? "设置日期" : "Set date", systemImage: "calendar.badge.plus")
                                .foregroundStyle(Color.accentInk)
                        }.buttonStyle(.plain)
                    }
                }
                Divider()
                Text(
                    zh
                        ? "新任务将进入看板的「待办」，并关联本文档及所选里程碑。当前产品中已有的同名任务会自动跳过。"
                        : "Tasks start in To do and link back to this spec and the selected milestone. Titles already on this product’s board are skipped."
                )
                .font(.callout).foregroundStyle(Color.dim).lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
            }.textFieldStyle(.roundedBorder).padding(18)
        }
    }

    private func field<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.callout.weight(.medium)).foregroundStyle(Color.dim)
            content()
        }
    }

    private func createTitle(_ count: Int) -> String {
        if zh { return count == 0 ? "创建任务" : "创建 \(count) 项任务" }
        if count == 0 { return "Create tasks" }
        return count == 1 ? "Create 1 task" : "Create \(count) tasks"
    }

    private func submit(_ batch: TaskBreakdown) {
        let tasks = batch.tasks(source: source, milestone: milestone, sprint: sprint, owner: owner, due: due)
        guard !tasks.isEmpty else { return }
        guard store.saveTasks(tasks) else {
            problem = store.error ?? (zh ? "请稍后重试。" : "Try again in a moment.")
            store.error = nil
            return
        }
        dismiss()
        store.go(.task)
        store.notify(
            zh
                ? "已创建 \(tasks.count) 项关联任务"
                : tasks.count == 1 ? "Created 1 linked task" : "Created \(tasks.count) linked tasks")
    }
}
