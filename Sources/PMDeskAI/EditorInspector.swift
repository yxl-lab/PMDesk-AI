import Foundation
import SwiftUI

/// Keep partially typed numbers (including "-" or an empty field) in the draft.
/// A failed parse must never silently reuse the previously saved value.
struct EditorFigures: Equatable {
    var reach: String
    var impact: String
    var confidence: String
    var effort: String
    var target: String
    var reading = ""
    var date = Date()
    let locale: Locale

    init(_ item: Item, locale: Locale) {
        self.locale = locale
        func string(_ number: Double) -> String {
            let raw = String(number)
            let text = raw.hasSuffix(".0") ? String(raw.dropLast(2)) : raw
            return text.replacingOccurrences(of: ".", with: locale.decimalSeparator ?? ".")
        }
        reach = string(item.reach)
        impact = string(item.impact)
        confidence = string(item.confidence)
        effort = string(item.effort)
        target = string(item.target)
    }

    func number(_ string: String) -> Double? {
        let input = string.trimmed.replacingOccurrences(of: locale.decimalSeparator ?? ".", with: ".")
        guard let number = Double(input), number.isFinite else { return nil }
        return number
    }

    var newReading: Reading? {
        guard let value = number(reading) else { return nil }
        return Reading(date: date, value: value)
    }

    func applying(to item: Item) -> Item? {
        var next = item
        if item.kind == .idea {
            guard let r = number(reach), r >= 0, let i = number(impact), i >= 0,
                let c = number(confidence), (0...100).contains(c), let e = number(effort), e > 0
            else { return nil }
            next.reach = r
            next.impact = i
            next.confidence = c
            next.effort = e
            guard next.rice.isFinite else { return nil }
        }
        if item.kind == .metric {
            guard let t = number(target) else { return nil }
            next.target = t
            if !reading.trimmed.isEmpty {
                guard let value = newReading else { return nil }
                next.readings.append(value)
            }
        }
        return next
    }
}

struct EditorInspector: View {
    @Binding var draft: Item
    @Binding var tags: String
    @Binding var figures: EditorFigures
    let zh: Bool
    let items: [Item]
    let open: (UUID) -> Void
    let create: (Kind) -> Void
    let canSave: Bool
    @State private var linkPicker = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                status
                if draft.kind == .idea {
                    Divider()
                    rice
                } else if draft.kind == .metric {
                    Divider()
                    readings
                }
                Divider()
                links
                Divider()
                details
            }
            .padding(18)
        }
        .textFieldStyle(.roundedBorder)
        .background(Color.mist)
    }

    private func caption(_ title: String) -> some View {
        Text(title).font(.system(size: 12, weight: .medium)).foregroundStyle(.secondary)
    }

    @ViewBuilder private var status: some View {
        HStack {
            caption(zh ? "状态" : "Status")
            Spacer()
            Picker(zh ? "状态" : "Status", selection: $draft.stage) {
                ForEach(Stage.allCases) { stage in
                    Text(stage.name(zh, draft.kind)).tag(stage)
                }
            }
            .labelsHidden().frame(width: 148)
        }
        HStack {
            caption(zh ? "负责人" : "Owner")
            Spacer()
            TextField(zh ? "未指定" : "Unassigned", text: $draft.owner)
                .accessibilityLabel(zh ? "负责人" : "Owner").frame(width: 148)
        }
        HStack {
            caption(draft.kind == .milestone ? (zh ? "发布日期" : "Release date") : (zh ? "截止日期" : "Due date"))
            Spacer()
            if draft.due != nil {
                DatePicker(
                    zh ? "日期" : "Date",
                    selection: Binding(
                        get: { draft.due ?? Date() },
                        set: { draft.due = $0 }
                    ), displayedComponents: .date
                )
                .labelsHidden()
                Button {
                    draft.due = nil
                } label: {
                    Label(zh ? "移除日期" : "Remove date", systemImage: "xmark.circle.fill")
                        .labelStyle(.iconOnly).foregroundStyle(.secondary)
                }.buttonStyle(.plain)
            } else {
                Button {
                    draft.due = Date()
                } label: {
                    Label(zh ? "设置日期" : "Set date", systemImage: "calendar.badge.plus")
                }.buttonStyle(.borderless)
            }
        }
    }

    private var sourceTitle: String {
        switch draft.kind {
        case .feedback: return zh ? "反馈渠道或来源" : "Channel or source"
        case .research: return zh ? "参与者编号或来源" : "Participant ID or source"
        case .competitor: return zh ? "竞品网址或版本" : "Website or version"
        case .design: return zh ? "原型链接" : "Prototype URL"
        case .metric: return zh ? "数据来源" : "Data source"
        default: return zh ? "来源或参考链接" : "Source or reference"
        }
    }

    @ViewBuilder private var details: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                caption(sourceTitle)
                Spacer()
                if let url = URL(string: draft.source.trimmed), url.host?.isEmpty == false,
                    ["http", "https"].contains(url.scheme?.lowercased() ?? "")
                {
                    Link(destination: url) {
                        Label(zh ? "打开链接" : "Open link", systemImage: "arrow.up.right.square")
                    }.font(.caption)
                }
            }
            TextField(draft.kind == .design ? "https://…" : sourceTitle, text: $draft.source)
                .accessibilityLabel(sourceTitle)
        }
        VStack(alignment: .leading, spacing: 5) {
            caption(zh ? "标签" : "Tags")
            TextField(zh ? "使用逗号分隔" : "Separate with commas", text: $tags, axis: .vertical)
                .lineLimit(1...3).accessibilityLabel(zh ? "标签" : "Tags")
            if draft.kind == .task || draft.kind == .feedback {
                Text(
                    draft.kind == .task
                        ? (zh ? "将迭代名称设为标签，方便筛选看板。" : "Use a sprint name to filter the board.")
                        : (zh ? "可标注客群或反馈主题。" : "Add a customer segment or topic.")
                )
                .font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private func field(_ title: String, value: Binding<String>) -> some View {
        HStack {
            caption(title)
            Spacer()
            TextField(title, text: value)
                .multilineTextAlignment(.trailing).monospacedDigit()
                .frame(width: 85)
        }
    }

    @ViewBuilder private var rice: some View {
        let scored = figures.applying(to: draft)
        VStack(spacing: 9) {
            HStack {
                Text(zh ? "RICE 评分" : "RICE score").font(.headline)
                Spacer()
                Text(scored?.rice.formatted(.number.precision(.fractionLength(0...2)).locale(figures.locale)) ?? "—")
                    .font(.system(size: 18, weight: .semibold, design: .rounded)).foregroundStyle(Color.accentInk)
            }
            field(zh ? "季度覆盖人数" : "Reach per quarter", value: $figures.reach)
            field(zh ? "单人影响程度" : "Impact per person", value: $figures.impact)
            field(zh ? "置信度 (%)" : "Confidence (%)", value: $figures.confidence)
            field(zh ? "投入人月" : "Person-months", value: $figures.effort)
            if scored == nil {
                Text(
                    zh
                        ? "覆盖和影响需非负，置信度为 0–100，投入需大于 0。"
                        : "Use nonnegative reach and impact, 0–100% confidence and effort above zero."
                )
                .foregroundStyle(.red).font(.caption)
            } else {
                Text(zh ? "覆盖人数 × 影响程度 × 置信度 ÷ 投入人月" : "Reach × impact × confidence ÷ effort")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder private var readings: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(zh ? "指标记录" : "Measurements").font(.headline)
            field(zh ? "目标值" : "Target", value: $figures.target)
            field(zh ? "单位" : "Unit", value: $draft.unit)
            caption(zh ? "新增数据点" : "Log a reading")
            HStack(spacing: 6) {
                DatePicker(zh ? "采集日期" : "Reading date", selection: $figures.date, displayedComponents: .date)
                    .labelsHidden()
                TextField(zh ? "数值" : "Value", text: $figures.reading).monospacedDigit()
                Button {
                    if let reading = figures.newReading {
                        draft.readings.append(reading)
                        draft.readings.sort { $0.date < $1.date }
                        figures.reading = ""
                    }
                } label: {
                    Label(zh ? "添加数据点" : "Add reading", systemImage: "plus").labelStyle(.iconOnly)
                }.disabled(figures.newReading == nil)
            }
            if figures.applying(to: draft) == nil {
                Text(zh ? "请填写有效的目标和数值。" : "Enter a valid target and reading.")
                    .font(.caption).foregroundStyle(.red)
            }
        }
        if !draft.readings.isEmpty {
            DisclosureGroup(zh ? "历史数据（\(draft.readings.count)）" : "History (\(draft.readings.count))") {
                ForEach(Array(draft.readings.enumerated().reversed()), id: \.offset) { index, reading in
                    HStack {
                        Text(reading.date, format: .dateTime.year().month().day()).foregroundStyle(.secondary)
                        Spacer()
                        Text(reading.value.formatted(.number.locale(figures.locale))).monospacedDigit()
                        Button {
                            draft.readings.remove(at: index)
                        } label: {
                            Label(zh ? "移除数据点" : "Remove reading", systemImage: "minus.circle")
                                .labelStyle(.iconOnly)
                        }.buttonStyle(.plain)
                    }.font(.callout).padding(.top, 6)
                }
            }
        }
    }

    @ViewBuilder private var links: some View {
        HStack {
            Text(zh ? "关联记录" : "Related work").font(.headline)
            Spacer()
            Button {
                linkPicker.toggle()
            } label: {
                Label(zh ? "关联已有记录" : "Link existing", systemImage: "link.badge.plus")
                    .font(.callout)
            }
            .buttonStyle(.borderless)
            .popover(isPresented: $linkPicker, arrowEdge: .leading) {
                EditorLinkPicker(links: $draft.links, items: items.filter { $0.id != draft.id }, zh: zh)
            }
        }
        VStack(alignment: .leading, spacing: 10) {
            ForEach(items.filter { draft.links.contains($0.id) }) { item in
                HStack(spacing: 8) {
                    Button {
                        open(item.id)
                    } label: {
                        HStack(alignment: .firstTextBaseline, spacing: 7) {
                            Image(systemName: item.kind.icon).frame(width: 16).foregroundStyle(Color.accentInk)
                            Text(item.title).lineLimit(2).multilineTextAlignment(.leading)
                        }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(zh ? "打开\(item.kind.single(zh))" : "Open \(item.kind.single(zh).lowercased())")
                    Button {
                        draft.links.removeAll { $0 == item.id }
                    } label: {
                        Label(zh ? "解除关联" : "Unlink", systemImage: "xmark").font(.caption2)
                            .labelStyle(.iconOnly).foregroundStyle(.secondary)
                    }.buttonStyle(.plain)
                }
            }
            Menu {
                ForEach(Kind.allCases) { kind in
                    Button {
                        create(kind)
                    } label: {
                        Label(kind.single(zh), systemImage: kind.icon)
                    }
                }
            } label: {
                Label(zh ? "保存并新建关联记录" : "Save and create linked…", systemImage: "plus")
            }
            .menuStyle(.borderlessButton).fixedSize().disabled(!canSave)
        }
    }
}

private struct EditorLinkPicker: View {
    @Binding var links: [UUID]
    let items: [Item]
    let zh: Bool
    @State private var query = ""
    @State private var filter: Kind?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                TextField(zh ? "搜索标题或标签" : "Search titles or tags", text: $query)
                Picker(zh ? "类型" : "Type", selection: $filter) {
                    Text(zh ? "全部" : "All types").tag(nil as Kind?)
                    ForEach(Kind.allCases) { kind in Text(kind.single(zh)).tag(Optional(kind)) }
                }.labelsHidden().frame(width: 124)
            }
            let matches = items.filter {
                (filter == nil || $0.kind == filter)
                    && (query.trimmed.isEmpty
                        || SearchIndex(([$0.title] + $0.tags).joined(separator: " ")).matches(query))
            }
            if matches.isEmpty {
                Text(zh ? "没有可关联的记录" : "No matching items").foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 3) {
                        ForEach(matches) { item in
                            let checked = links.contains(item.id)
                            Button {
                                if checked { links.removeAll { $0 == item.id } } else { links.append(item.id) }
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: item.kind.icon).frame(width: 20)
                                    Text(item.title).lineLimit(1).frame(maxWidth: .infinity, alignment: .leading)
                                    Image(systemName: checked ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(checked ? Color.accentInk : Color.secondary)
                                }
                                .padding(7)
                                .background(
                                    Color.brandBlue.opacity(checked ? 0.09 : 0), in: RoundedRectangle(cornerRadius: 6)
                                )
                                .contentShape(Rectangle())
                            }.buttonStyle(.plain)
                        }
                    }
                }
            }
            HStack {
                Text(zh ? "已关联 \(links.count) 条" : "\(links.count) linked").foregroundStyle(.secondary)
                Spacer()
                Button(zh ? "完成" : "Done") { dismiss() }.keyboardShortcut(.defaultAction)
            }
        }.padding(14).frame(width: 375, height: 320)
    }
}
