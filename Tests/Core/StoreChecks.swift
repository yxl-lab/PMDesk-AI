import Foundation

extension CoreChecks {
    static func workflow(_ folder: URL, _ defaults: UserDefaults) throws {
        let url = folder.appendingPathComponent("workflow.sqlite")
        let store = Store(url: url, defaults: defaults)
        check(store.current == nil && !store.available && !store.recovery, "first launch")
        let project = Product(name: "Studio")
        check(store.add(project) && store.available, "create product")
        store.language = "en"
        store.theme = "dark"
        check(
            !store.zh && store.locale.language.languageCode == "en" && store.scheme == .dark,
            "English with dark appearance")
        check(store.locale.region == Locale.current.region, "preserve region in English")
        let note = Item(
            kind: .feedback, title: "用户反馈", body: "Target group\nReview link",
            owner: "Nora", source: "Helpdesk", tags: ["Beta", "Invite"])
        check(store.save(note), "save feedback")
        for term in ["yonghufankui", "YHFK", "nOra", "helpdesk", "invite", "targetgroup", "feedBACK"] {
            check(store.matches(note, term), "search current product by " + term)
        }
        store.create(.idea, from: note, stage: .active)
        guard case .edit(let draft) = store.panel else { fatalError("missing related draft") }
        check(draft.links == [note.id] && draft.tags == note.tags && draft.stage == .active, "related draft metadata")
        check(
            draft.body.hasPrefix(Templates.body(for: .idea, zh: false))
                && draft.body.contains("> Target group\n> Review link"), "quoted source and template")
        check(!store.available && store.items.count == 1, "draft remains unsaved")
        store.panel = nil
        check(store.save(draft), "commit related item")
        store.open(id: note.id)
        guard case .edit(let linked) = store.panel else { fatalError("missing linked record") }
        check(linked.links == [draft.id], "related record round trip")
        store.panel = nil
        let before = store.library
        store.language = "zh"
        store.theme = "light"
        check(
            store.zh && store.locale.language.languageCode == "zh" && store.scheme == .light,
            "Chinese with light appearance")
        check(store.locale.region == Locale.current.region, "preserve region in Chinese")
        check(store.library == before, "switching locales and themes leaves records alone")
        store.create(.spec, from: draft)
        guard case .edit(let chinese) = store.panel else { fatalError("missing Chinese draft") }
        check(
            chinese.body.hasPrefix(Templates.body(for: .spec, zh: true)) && chinese.body.contains("来源摘录"),
            "linked document follows new language")
        store.panel = nil
        store.go(.feedback)
        store.query = "test"
        let other = Product(name: "另一个产品")
        check(store.add(other) && store.page == nil && store.query == "", "switch resets filters")
        check(!store.matches(note, "YHFK") && store.items.isEmpty, "product isolation")
        check(!store.save(draft) && store.items.isEmpty && store.error != nil, "reject cross-product edges")
        store.error = nil
        store.select(project.id)
        check(store.matches(note, "YHFK") && store.items.count == 2, "switch reindexes")
        let restart = Store(url: url, defaults: defaults)
        check(
            restart.current?.id == project.id && restart.theme == "light" && restart.zh,
            "restore selection and preferences")
        check(restart.items.first?.links == [draft.id] && restart.matches(note, "YHFK"), "persistent links and search")
        check(restart.delete(draft) && restart.items.first?.links.isEmpty == true, "delete on disk")
        check(!store.delete(note) && store.error != nil && store.items.count == 2, "stale store cannot delete")
        restart.restorePrevious()
        check(restart.items.count == 2 && restart.items.first?.links == [draft.id], "restore deleted item and links")
        check(restart.removeCurrent() && restart.current?.id == other.id, "removing product selects remaining one")
        check(restart.removeCurrent() && restart.current == nil, "empty after last product removed")
        let empty = Store(url: url, defaults: defaults)
        check(empty.current == nil && !empty.recovery, "restart after removing last product")
        empty.restorePrevious()
        check(empty.current?.id == other.id, "undo product removal after restart")
        empty.language = "auto"
        empty.theme = "auto"
        check(
            empty.scheme == nil && empty.zh == (Locale.preferredLanguages.first?.hasPrefix("zh") == true),
            "automatic interface preferences")
    }

    static func measure(_ folder: URL, _ defaults: UserDefaults) throws {
        // Construct one fixture in linear time, then measure actual Store writes, restarts and search.
        let url = folder.appendingPathComponent("scale.sqlite")
        let items = (0..<1000).map { i in
            Item(
                kind: Kind.allCases[i % Kind.allCases.count],
                title: i.isMultiple(of: 2) ? "产品反馈 \(i)" : "Product feedback \(i)",
                body: i.isMultiple(of: 2)
                    ? "确认访客权限，核对移动端埋点和过期链接的恢复路径。"
                    : "Check guest permissions, mobile tracking and recovery after a link expires.",
                tags: ["review"], updated: time)
        }
        let product = Product(name: "Benchmark", items: items)
        let original = Store(url: url, defaults: defaults)
        let start = ProcessInfo.processInfo.systemUptime
        check(original.add(product), "bulk write")
        let wrote = ProcessInfo.processInfo.systemUptime
        let reloaded = Store(url: url, defaults: defaults)
        let opened = ProcessInfo.processInfo.systemUptime
        check(reloaded.items == items, "bulk reload")
        let found = reloaded.items.filter { reloaded.matches($0, "chanpinfankui") }
        let searched = ProcessInfo.processInfo.systemUptime
        check(found.count == 500, "Pinyin across mixed-language data")
        var changed = items[0]
        changed.title = "Renamed record"
        check(reloaded.save(changed), "single edit in large product")
        let saved = ProcessInfo.processInfo.systemUptime
        check(reloaded.matches(changed, "renamed") && !reloaded.matches(changed, "chanpinfankui"), "refresh index")
        func milliseconds(_ delta: Double) -> String { String(format: "%.1f", delta * 1000) }
        print(
            "1,000 records · write/index \(milliseconds(wrote-start)) ms · reopen/index \(milliseconds(opened-wrote)) ms · Pinyin search \(milliseconds(searched-opened)) ms · single edit \(milliseconds(saved-searched)) ms"
        )
    }
}
