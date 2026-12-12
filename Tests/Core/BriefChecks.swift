import Foundation

extension CoreChecks {
    static func briefs() throws {
        for zh in [false, true] {
            let p = Sample.product(zh: zh, now: time)
            let release = p.items.first { $0.kind == .milestone }!
            let feedback = p.items.first { $0.kind == .feedback }!
            let locale = Locale(identifier: zh ? "zh-Hans-CN" : "en-US")
            let brief = ReleaseBrief(id: release.id, items: p.items, zh: zh, locale: locale, now: time)!
            let data = brief.groups.flatMap(\.items)
            check(Set(data.map(\.id)).count == data.count, "cyclic graph terminates and de-duplicates")
            check(data.contains(feedback), "indirectly linked feedback")
            check(data.filter { $0.kind == .task }.count == 8, "exclude work in other releases")
            check(brief.risks.count == 1, "overdue alert")
            check(brief.markdown(includeQuotes: true).contains(feedback.body), "opt-in quote")
            check(!brief.markdown(includeQuotes: false).contains(feedback.body), "omit quote")
            check(brief.markdown(includeQuotes: true).contains("58.4%"), "latest measurement")
            var records = p.items
            for i in records.indices where [.decision, .milestone].contains(records[i].kind) {
                records[i].body +=
                    "\n\n## Source excerpt\n> Private quote\n> ## 来源摘录\n> > VIP客户\n\n## 来源摘录\n> 隐私\n\nKeep this."
            }
            let filtered = ReleaseBrief(id: release.id, items: records, zh: zh, locale: locale, now: time)!
            let clean = filtered.markdown(includeQuotes: false)
            check(
                !clean.contains("Private quote") && !clean.contains("VIP") && !clean.contains("隐私")
                    && clean.contains("Keep this."), "no inherited quotes")
            check(filtered.markdown(includeQuotes: true).contains("Private quote"), "quote preference")
            check(0.003.measurement(locale) == "0.003" && 0.00001.measurement(locale) != "0", "small positive readings")
            let empty = Item(kind: .milestone, title: "Empty")
            check(
                ReleaseBrief(id: empty.id, items: [empty], zh: zh, locale: locale)!.risks.count == 3, "empty milestone")
            check(
                ReleaseBrief(id: feedback.id, items: p.items, zh: zh, locale: locale) == nil, "reject wrong record kind"
            )
        }
    }
}
