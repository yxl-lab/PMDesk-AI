import Foundation

@main
struct BreakdownChecks {
    @MainActor static func main() throws {
        let mixed = Item(
            kind: .spec, title: "Guest reviews",
            body: """
                ## Scope
                - Ignore ordinary bullets outside acceptance criteria
                * [ ] Check the invite flow
                - [X] Done
                - [x] Also done
                - [✓] Finished
                > - [ ] Quoted material is not a task
                ```markdown
                - [ ] Literal example
                ```
                ## Acceptance criteria
                - Allow comments
                + Send notification
                1. Test desktop
                2) Test mobile
                ## Non-goals
                - Do not import
                **验收标准**
                - 访客可评论
                2、链接过期后可重新申请
                ## 来源摘录
                > - [ ] 不要导入原话
                """)
        let expected = [
            "Check the invite flow", "Allow comments", "Send notification",
            "Test desktop", "Test mobile", "访客可评论", "链接过期后可重新申请",
        ]
        precondition(TaskBreakdown.suggestions(in: mixed) == expected.joined(separator: "\n"))
        let empty = TaskBreakdown.suggestions(in: Item(kind: .spec, title: "Empty"))
        precondition(empty.isEmpty)
        let old = Item(kind: .task, title: "Allow  Comments", stage: .done)
        let note = Item(kind: .note, title: "Send notification")
        let paste = " Allow comments \r\n* [ ] Send notification\r\n- [x] Done\r\n\r\nSEND NOTIFICATION\r\n手动添加"
        let batch = TaskBreakdown(text: paste, items: [old, note])
        precondition(batch.candidates.map(\.id) == [0, 1, 4, 5])
        precondition(batch.candidates.map(\.status) == [.existing, .ready, .repeated, .ready])
        precondition(batch.ready.map(\.title) == ["Send notification", "手动添加"])
        precondition(batch.skipped == 2)
        let released = Item(kind: .milestone, title: "Old", stage: .done)
        let first = Item(kind: .milestone, title: "Now", stage: .active)
        let next = Item(kind: .milestone, title: "Next")
        var linked = mixed
        linked.links = [released.id, first.id, next.id]
        precondition(TaskBreakdown.milestone(for: linked, in: [released]) == nil)
        precondition(TaskBreakdown.milestone(for: linked, in: [released, first]) == first.id)
        precondition(TaskBreakdown.milestone(for: linked, in: [first, next]) == nil)
        print("Passed bilingual spec extraction, exclusions, milestone selection and duplicate preview")

        let scratch = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        let suite = "PlanstrandBreakdown-\(UUID())"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        for zh in [false, true] {
            let url = scratch.appending(path: zh ? "zh.sqlite" : "en.sqlite")
            let store = Store(url: url, defaults: defaults)
            let product = Sample.product(zh: zh)
            precondition(store.add(product))
            let before = store.library
            let spec = store.items.first { $0.kind == .spec }!
            let text = TaskBreakdown.suggestions(in: spec)
            let release = TaskBreakdown.milestone(for: spec, in: store.items)!
            let proposal = TaskBreakdown(text: text, items: store.items)
            precondition(proposal.ready.count == 2)
            let due = Date(timeIntervalSince1970: 1_800_000_000)
            let tasks = proposal.tasks(source: spec, milestone: release, sprint: " Cycle 7 ", owner: " Li ", due: due)
            precondition(
                tasks.allSatisfy {
                    $0.kind == .task && $0.stage == .todo && $0.owner == "Li" && $0.tags == ["Cycle 7"] && $0.due == due
                        && $0.links == [spec.id, release]
                })
            let standalone = proposal.tasks(source: spec, milestone: nil, sprint: " ", owner: "", due: nil)
            precondition(standalone.allSatisfy { $0.links == [spec.id] && $0.due == nil && $0.tags.isEmpty })
            precondition(store.library == before)

            var invalid = tasks
            invalid[1].links.append(UUID())
            precondition(!store.saveTasks(invalid))
            precondition(store.library == before)
            let persisted = try Vault(url: url).read()
            precondition(persisted.current?.items.map(\.id) == product.items.map(\.id))
            store.error = nil
            precondition(store.saveTasks(tasks))
            let reopened = try Vault(url: url).read()
            try reopened.validate()
            let items = reopened.current!.items
            for key in [spec.id, release] {
                let parent = items.first { $0.id == key }!
                precondition(tasks.allSatisfy { parent.links.contains($0.id) })
            }
            precondition(items.first { $0.id == spec.id }?.body == spec.body)
            precondition(TaskBreakdown(text: text, items: items).ready.isEmpty)
            let prior = try Vault(url: url).read(previous: true)
            precondition(prior.current?.items.map(\.id) == product.items.map(\.id))
        }
        print("Passed atomic saves, rollback, relaunch, both backlinks and repeat prevention")
    }
}
