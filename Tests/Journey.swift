import SwiftUI

/// Run the workflow with the production store, view tree and local persistence.
/// Arguments are an isolated directory. No events leave the test executable.
@main @MainActor struct Journey {
    static func main() throws {
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.prohibited)
        let folder = URL(fileURLWithPath: CommandLine.arguments[1])
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for zh in [false, true] {
            let suite = "Journey." + UUID().uuidString
            let defaults = UserDefaults(suiteName: suite)!
            defer { defaults.removePersistentDomain(forName: suite) }
            let url = folder.appending(path: suite + ".sqlite")
            let store = Store(url: url, defaults: defaults)
            store.language = zh ? "zh" : "en"
            func t(_ en: String, _ cn: String) -> String { zh ? cn : en }
            func snapshot<V: View>(_ view: V, _ name: String, w: Int = 1000, h: Int = 680) throws {
                let root = view.frame(width: CGFloat(w), height: CGFloat(h))
                    .environment(\.locale, store.locale).defaultAppStorage(defaults)
                let host = NSHostingView(rootView: root)
                let window = NSWindow(
                    contentRect: NSRect(x: 0, y: 0, width: w, height: h), styleMask: .borderless, backing: .buffered,
                    defer: false)
                window.contentView = host
                host.layoutSubtreeIfNeeded()
                RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.1))
                let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds)!
                host.cacheDisplay(in: host.bounds, to: rep)
                try rep.representation(using: .png, properties: [:])!.write(
                    to: folder.appending(path: store.language + "-" + name + ".png"))
                window.contentView = nil
            }
            func draft(_ kind: Kind, _ parent: Item? = nil) -> Item {
                store.create(kind, from: parent)
                guard case .edit(let item) = store.panel else { fatalError() }
                store.panel = nil
                return item
            }
            func commit(_ item: Item) { precondition(store.save(item), store.error ?? "") }
            precondition(store.current == nil)
            try snapshot(Workspace(store: store), "01-welcome")
            precondition(store.add(Product(name: t("Fern Calendar", "青叶日历"))))
            try snapshot(Workspace(store: store), "02-empty")
            var customer = draft(.feedback)
            customer.title = t("No alert before a recurring meeting", "循环会议没有提前提醒")
            customer.body = t(
                "I missed the weekly check-in because the invite only alerted me once.", "只在第一次收到提醒，后面两次周会都迟到了。")
            customer.source = t("Support · Fern beta", "客服 · 青叶内测")
            commit(customer)
            try snapshot(Workspace(store: store), "03-followup")
            var idea = draft(.idea, customer)
            idea.title = t("Repeat reminders", "重复提醒")
            idea.body = t("Remind the organizer before each occurrence.", "每次会议前提醒组织者。")
            idea.reach = 900
            idea.impact = 2
            idea.confidence = 75
            idea.effort = 1.5
            commit(idea)
            precondition(idea.rice == 900)
            store.go(.idea)
            try snapshot(Workspace(store: store), "04-priority")
            var spec = draft(.spec, idea)
            spec.title = t("Reminder rules", "提醒规则")
            spec.body = t(
                "## Acceptance criteria\n- [ ] Send one alert per meeting\n- [ ] Skip cancelled occurrences",
                "## 验收标准\n- [ ] 每次会议提醒一次\n- [ ] 已取消的会议不提醒")
            commit(spec)
            var milestone = draft(.milestone, spec)
            milestone.title = t("Reminders pilot", "重复提醒内测")
            milestone.body = t("Ship to one pilot team.", "开放给一个种子团队。")
            milestone.due = Date().addingTimeInterval(86400 * 7)
            commit(milestone)
            let saved = store.items.first { $0.id == spec.id }!
            try snapshot(EditorView(item: saved, store: store), "05-spec", w: 944, h: 648)
            var task = draft(.task, saved)
            task.title = t("Skip cancelled occurrences", "已取消的会议不提醒")
            task.body = ""
            commit(task)
            guard let first = ReleaseBrief(id: milestone.id, items: store.items, zh: zh, locale: store.locale) else {
                fatalError()
            }
            print("Task created from spec counted in milestone:", first.groups[3].items.count)
            store.go(.milestone)
            try snapshot(Workspace(store: store), "06-milestone")
            precondition(first.groups[3].items.count == 1 && Set(task.links) == [spec.id, milestone.id])
            task.stage = .done
            commit(task)
            var metric = draft(.metric, milestone)
            metric.title = t("Reminder delivery", "提醒送达率")
            metric.unit = "%"
            metric.target = 98
            metric.readings = [Reading(date: Date(), value: 97.2)]
            commit(metric)
            store.go(.metric)
            try snapshot(Workspace(store: store), "07-outcome")
            let brief = ReleaseBrief(id: milestone.id, items: store.items, zh: zh, locale: store.locale)!
            precondition(brief.risks.isEmpty && brief.groups[0].items.contains { $0.id == customer.id })
            precondition(brief.groups[3].items.allSatisfy { $0.stage == .done })
            try snapshot(TraceView(store: store, root: milestone.id), "08-brief", w: 815, h: 610)
            var retro = draft(.meeting, milestone)
            retro.title = t("Pilot review", "内测复盘")
            retro.body = brief.markdown(includeQuotes: false)
            commit(retro)
            store.go(nil)
            try snapshot(Workspace(store: store), "09-today")
            let data = try store.library.data(pretty: true)
            let library = try Library.read(data)
            let reopened = Store(url: url, defaults: defaults)
            precondition(library == reopened.library)
            precondition(reopened.items.first(where: { $0.id == milestone.id })!.links.contains(retro.id))
            precondition(reopened.matches(customer, zh ? "xunhuan" : "recurring"))
            reopened.language = zh ? "en" : "zh"
            precondition(reopened.library == library)
            print(
                "Passed", store.language,
                "fresh workspace → feedback → RICE → spec → milestone → delivery → outcome → retrospective → backup/reopen → language change"
            )
        }
    }
}
