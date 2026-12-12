import Foundation
import SQLite3

@main
@MainActor
struct CoreChecks {
    private static var count = 0
    static let time = Date(timeIntervalSince1970: 1_800_000_000)

    static func check(
        _ result: Bool, _ description: String,
        file: StaticString = #fileID, line: UInt = #line
    ) {
        guard result else { fatalError("FAILED: " + description, file: file, line: line) }
        count += 1
    }

    @discardableResult
    static func rejected(_ description: String, _ perform: () throws -> Void) -> Error {
        do {
            try perform()
            fatalError("Invalid input accepted: " + description)
        } catch {
            count += 1
            return error
        }
    }

    static func main() throws {
        // A fresh subfolder and suite keep every run isolated from the installed app.
        let runID = "Planstrand.test." + UUID().uuidString
        let directory = URL(fileURLWithPath: CommandLine.arguments[1]).appendingPathComponent(runID)
        let defaults = UserDefaults(suiteName: runID)!
        defer { defaults.removePersistentDomain(forName: runID) }
        try examples()
        try briefs()
        try history()
        try backupValidation()
        try persistence(directory, defaults)
        try compatibility(directory, defaults)
        try workflow(directory, defaults)
        try measure(directory, defaults)
        print("Core checks passed (\(count))")
    }

    static func examples() throws {
        let en = Sample.product(zh: false, now: time)
        let zh = Sample.product(zh: true, now: time)
        check(
            !en.vision.isEmpty && !zh.vision.isEmpty && en.vision != zh.vision && en.name != zh.name,
            "independent sample products")
        for product in [en, zh] {
            let library = Library(products: [product], selection: product.id)
            check(try Library.read(library.data(pretty: true)) == library, "sample JSON, dates, links")
            check(Set(product.items.map(\.kind)) == Set(Kind.allCases), "sample includes every kind")
            check(Set(product.items.filter { $0.kind == .task }.map(\.stage)) == Set(Stage.allCases), "board columns")
            check(product.items.contains { ($0.due ?? .distantFuture) < time && $0.stage != .done }, "overdue work")
            check(product.items.contains { $0.pinned }, "pinned work")
            check(
                product.items.contains { $0.kind == .metric && $0.readings.count > 2 && $0.target > 0 }, "time series")
            var candidates = product.items.filter { $0.kind == .feedback }
            for kind in [Kind.idea, .spec, .milestone, .metric] {
                let links = Set(candidates.flatMap(\.links))
                candidates = product.items.filter { links.contains($0.id) && $0.kind == kind }
                check(!candidates.isEmpty, "sample path to " + kind.rawValue)
            }
        }
        for kind in Kind.allCases {
            check(kind.name(true) != kind.name(false) && kind.single(true) != kind.single(false), "bilingual labels")
            for stage in Stage.allCases {
                check(stage.name(true, kind) != stage.name(false, kind), "bilingual status")
            }
            for zh in [false, true] {
                let templates = Templates.entries(for: kind, zh: zh)
                check(
                    !templates.isEmpty && templates.allSatisfy { !$0.name.trimmed.isEmpty && !$0.body.trimmed.isEmpty },
                    "usable templates for " + kind.rawValue)
                check(templates.first?.body == Templates.body(for: kind, zh: zh), "consistent default")
                check(Set(templates.map(\.name)).count == templates.count, "distinct template names")
            }
        }
        check(Templates.body(for: .spec, zh: true).contains("埋点"), "Chinese tracking guidance")
        check(Templates.body(for: .spec, zh: false).contains("Given"), "English acceptance example")
        check(Templates.body(for: .research, zh: false).contains("triggered"), "English interview prompt")

        let index = SearchIndex("产品需求 Café Ｂｅｔａ\n用户反馈")
        for query in ["产品", "chanpinxuqiu", "CPXQ", "yonghufankui", "YHFK", "cafe", "B E TA", ""] {
            check(index.matches(query), "search " + query)
        }
        check(!index.matches("nomatch1234"), "absent search term")
    }

    static func history() throws {
        var lib = Library()
        var source = Item(kind: .feedback, title: "  Source \n", body: "Quote")
        rejected("requires selection") { try lib.upsert(source) }
        lib.add(Product(name: "Research"))
        try lib.upsert(source, now: time)
        source = lib.current!.items[0]
        check(source.title == "Source", "trim titles")
        var backlog = Item(
            kind: .idea, title: "Idea", body: "Draft one", links: [source.id],
            reach: 12, impact: 3, confidence: 50, effort: 2)
        check(backlog.rice == 9, "RICE confidence as a percentage")
        try lib.upsert(backlog, now: time)
        check(lib.current!.items[0].links == [backlog.id], "automatic backlink")
        backlog.stage = .review
        try lib.upsert(backlog, now: time)
        check(lib.current!.items[1].revisions.isEmpty, "metadata changes preserve text history")
        backlog.title = "New title"
        try lib.upsert(backlog, now: time.addingTimeInterval(1))
        backlog.body = "Draft two"
        try lib.upsert(backlog, now: time.addingTimeInterval(2))
        let snapshots = lib.current!.items[1].revisions
        check(snapshots.map(\.title) == ["New title", "Idea"], "newest snapshot first")
        check(
            snapshots[0].body == "Draft one" && snapshots[0].date == time.addingTimeInterval(1),
            "prior content and date")
        backlog.title = snapshots[1].title
        backlog.body = snapshots[1].body
        backlog.links = []
        try lib.upsert(backlog, now: time.addingTimeInterval(3))
        check(lib.current!.items[1].revisions.first?.body == "Draft two", "reverting creates a new revision")
        check(lib.current!.items[0].links.isEmpty, "unlink removes backlink")
        backlog.links = [source.id]
        try lib.upsert(backlog, now: time)
        try lib.upsert(
            Item(
                kind: .metric, title: "Metric", links: [source.id, backlog.id],
                readings: [Reading(date: time, value: 2), Reading(date: time.addingTimeInterval(-1), value: 1)]),
            now: time)
        check(lib.current!.items[2].readings.map(\.value) == [1, 2], "chronological readings")
        check(try Library.read(lib.data()) == lib, "graph and revision backup round trip")
        let before = lib
        backlog.links = [backlog.id]
        rejected("self link") { try lib.upsert(backlog) }
        backlog.links = [UUID()]
        rejected("dangling link") { try lib.upsert(backlog) }
        check(before == lib, "bad edges are atomic")
        lib.delete(source.id)
        try lib.validate()
        check(
            lib.current!.items.count == 2 && lib.current!.items.allSatisfy { !$0.links.contains(source.id) },
            "delete removes all inbound edges")
        check(lib.current!.items[1].links == [backlog.id], "delete preserves other edges")
    }

    static func backupValidation() throws {
        let item = Item(kind: .idea, title: "Intact", updated: time)
        let product = Product(name: "A", items: [item])
        let valid = Library(products: [product], selection: product.id)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .secondsSince1970
        let changes: [(String, (inout Library) -> Void)] = [
            ("new schema", { $0.version = 99 }),
            ("missing selection", { $0.selection = UUID() }),
            ("duplicate product", { $0.products.append(product) }),
            ("blank name", { $0.products[0].name = "  " }),
            ("duplicate item", { $0.products[0].items.append(item) }),
            ("empty title", { $0.products[0].items[0].title = "\n" }),
            ("dangling edge", { $0.products[0].items[0].links = [UUID()] }),
            ("asymmetric edge", { $0.products[0].items.append(Item(kind: .task, title: "T", links: [item.id])) }),
            (
                "duplicate revision",
                {
                    let snapshot = Revision(date: time, title: "Snapshot", body: "Body")
                    $0.products[0].items[0].revisions = [snapshot, snapshot]
                }
            ),
            ("invalid confidence", { $0.products[0].items[0].confidence = 101 }),
            ("zero effort", { $0.products[0].items[0].effort = 0 }),
            ("negative reach", { $0.products[0].items[0].reach = -1 }),
        ]
        for (label, mutate) in changes {
            var bad = valid
            mutate(&bad)
            let data = try encoder.encode(bad)
            rejected(label) { _ = try Library.read(data) }
        }
        let data = try valid.data()
        rejected("truncated file") { _ = try Library.read(data.dropLast()) }
        rejected("unrecognized JSON") { _ = try Library.read(Data("{}".utf8)) }
        var invalid = valid
        invalid.products[0].items[0].target = .infinity
        rejected("infinite target") { _ = try invalid.data() }
    }

    static func persistence(_ folder: URL, _ defaults: UserDefaults) throws {
        let url = folder.appendingPathComponent("history.sqlite")
        var library = Library()
        let db = try Vault(url: url)
        check(try db.read() == library, "empty first launch")
        rejected("no previous state") { _ = try db.read(previous: true) }
        let other = try Vault(url: url)
        _ = try other.read()
        library.add(Sample.product(zh: false, now: time))
        try db.write(library)
        let error = rejected("stale write") { try other.write(Library()) }
        guard case LibraryError.conflict = error else { fatalError("expected stale generation conflict") }
        check(try other.read() == library, "conflict rolls back, reread succeeds")
        let previous = library
        library.add(Sample.product(zh: true, now: time))
        try other.write(library)
        check(try db.read() == library && db.read(previous: true) == previous, "previous generation")
        var invalid = library
        invalid.selection = UUID()
        rejected("invalid write") { try db.write(invalid) }
        check(try db.read() == library, "failed validation preserves the database")
        try db.write(previous)
        check(try db.read(previous: true) == library, "restore keeps the replaced version available")
        check(try Vault(url: url).read() == previous, "fresh connection reads latest generation")

        // Simulate damage to the latest record in this temporary database only.
        var sql: OpaquePointer?
        check(sqlite3_open(url.path, &sql) == SQLITE_OK, "open isolated SQLite fixture")
        defer { sqlite3_close(sql) }
        let damage = "UPDATE library SET data = X'00' WHERE id = (SELECT MAX(id) FROM library)"
        check(sqlite3_exec(sql, damage, nil, nil, nil) == SQLITE_OK, "write malformed fixture")
        let recovery = Store(url: url, defaults: defaults)
        check(recovery.recovery && recovery.error != nil, "detect malformed latest record")
        recovery.restorePrevious()
        check(!recovery.recovery && recovery.library == library, "recover previous generation")
        check(try Vault(url: url).read() == library, "restored state survives restart")
    }
}
