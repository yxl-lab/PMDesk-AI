import Foundation

/// Follow the milestone's direct links, then trace upstream through specs and ideas only.
/// Never include work from another milestone just because it shares a metric or a note.
struct ReleaseBrief {
    let release: Item
    let groups: [Group]
    let risks: [String]
    let zh: Bool
    let locale: Locale

    struct Group: Identifiable {
        let title: String
        let symbol: String
        let kind: Kind
        let items: [Item]
        var id: Kind { kind }
    }
    init?(id: UUID, items: [Item], zh: Bool, locale: Locale, now: Date = Date()) {
        let byID = Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
        guard let release = byID[id], release.kind == .milestone else { return nil }
        self.release = release
        self.zh = zh
        self.locale = locale
        var seen: Set<UUID> = [id]
        var linked: [Item] = []
        func include(_ item: Item) {
            guard item.kind != .milestone, seen.insert(item.id).inserted else { return }
            linked.append(item)
        }
        for key in release.links { if let item = byID[key] { include(item) } }
        var cursor = 0
        while cursor < linked.count {
            let item = linked[cursor]
            cursor += 1
            guard [.spec, .idea, .research, .decision].contains(item.kind) else { continue }
            for key in item.links {
                guard let upstream = byID[key] else { continue }
                if [.feedback, .competitor, .research, .decision, .design].contains(upstream.kind)
                    || (item.kind == .spec && upstream.kind == .idea)
                {
                    include(upstream)
                }
            }
        }
        func group(_ en: String, _ cn: String, _ symbol: String, _ kinds: [Kind]) -> Group {
            Group(title: zh ? cn : en, symbol: symbol, kind: kinds[0], items: linked.filter { kinds.contains($0.kind) })
        }
        let sections = [
            group("Customer evidence", "用户证据", "quote.bubble", [.feedback, .research, .competitor]),
            group("Scope & decisions", "需求与取舍", "arrow.triangle.branch", [.idea, .decision]),
            group("Specs & flows", "方案与流程", "doc.text", [.spec, .design]),
            group("Delivery", "交付进度", "checklist", [.task]),
            group("Outcomes", "效果验证", "chart.xyaxis.line", [.metric]),
            group("Follow-up", "回访与复盘", "calendar", [.meeting, .note]),
        ]
        groups = sections
        var alerts: [String] = []
        if sections[0].items.isEmpty { alerts.append(zh ? "未关联用户证据" : "No customer evidence") }
        if sections[3].items.isEmpty { alerts.append(zh ? "尚未拆分任务" : "No delivery tasks") }
        if !sections[4].items.contains(where: { !$0.readings.isEmpty }) {
            alerts.append(zh ? "缺少指标读数" : "No metric readings")
        }
        let overdue = sections[3].items.filter {
            $0.stage != .done && ($0.due ?? .distantFuture) < Calendar.current.startOfDay(for: now)
        }
        if !overdue.isEmpty {
            alerts.append(
                zh ? "\(overdue.count) 项任务逾期" : overdue.count == 1 ? "1 overdue task" : "\(overdue.count) overdue tasks"
            )
        }
        if release.stage == .done && sections[3].items.contains(where: { $0.stage != .done }) {
            alerts.append(zh ? "已发布，仍有未完成任务" : "Released with unfinished tasks")
        }
        risks = alerts
    }

    func detail(_ item: Item) -> String {
        func number(_ value: Double) -> String {
            value.measurement(locale)
        }
        var parts = [item.stage.name(zh, item.kind), item.owner]
        if [.feedback, .research, .competitor].contains(item.kind) { parts.append(item.source) }
        if let due = item.due { parts.append(due.formatted(.dateTime.year().month(.abbreviated).day().locale(locale))) }
        if item.kind == .idea { parts.append("RICE " + number(item.rice)) }
        if item.kind == .metric {
            if let last = item.readings.last { parts.append(number(last.value) + item.unit) }
            parts.append((zh ? "目标 " : "Goal ") + number(item.target) + item.unit)
        }
        return parts.filter { !$0.isEmpty }.joined(separator: " · ")
    }

    func markdown(includeQuotes: Bool) -> String {
        // A linked draft may have inherited one or more source extracts across languages.
        func body(_ item: Item) -> String {
            if includeQuotes { return item.body }
            var skipping = false
            return item.body.components(separatedBy: "\n").filter { line in
                if ["## Source excerpt", "## 来源摘录"].contains(line.trimmed) {
                    skipping = true
                    return false
                }
                if skipping && line.trimmed.hasPrefix(">") { return false }
                if !line.trimmed.isEmpty { skipping = false }
                return true
            }.joined(separator: "\n").trimmed
        }
        var lines = ["# " + release.title, "", detail(release), "", body(release)]
        if !risks.isEmpty { lines += ["", "## " + (zh ? "需要关注" : "Needs attention"), ""] + risks.map { "- " + $0 } }
        for group in groups where !group.items.isEmpty {
            lines += ["", "## " + group.title, ""]
            for item in group.items {
                lines.append("- **" + item.title + "** — " + detail(item))
                if (item.kind == .feedback && includeQuotes || item.kind == .decision) && !item.body.isEmpty {
                    guard !body(item).isEmpty else { continue }
                    lines += ["", "> " + body(item).replacingOccurrences(of: "\n", with: "\n> "), ""]
                }
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }
}
