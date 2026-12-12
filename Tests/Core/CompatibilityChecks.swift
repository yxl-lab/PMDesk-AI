import Foundation
import SQLite3

extension CoreChecks {
    /// Written by v1.1.0 (7ed4fb3) using fixed dates, IDs and invented content. Avoid generating
    /// test input with the current encoder, which could hide an incompatible schema change.
    static func compatibility(_ folder: URL, _ defaults: UserDefaults) throws {
        let source = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        let fixture = try Data(contentsOf: source.appending(path: "Fixtures/library-v1.1.0.json"))
        let root = source.deletingLastPathComponent().deletingLastPathComponent()
        let plist = try Data(contentsOf: root.appending(path: "Info.plist"))
        let info = try PropertyListSerialization.propertyList(from: plist, format: nil) as? [String: Any]
        check(info?["CFBundleIdentifier"] as? String == "io.github.yxl-lab.Roadsprig", "retain v1.1 defaults domain")
        check(
            Store.databaseURL == URL.applicationSupportDirectory.appending(path: "Roadsprig/Library.sqlite"),
            "retain v1.1 library location")

        // Only the URL above is compared. All I/O goes to the throwaway suite and database.
        let url = folder.appending(path: "upgrade.sqlite")
        try seedLegacyDatabase(url, data: fixture)
        defaults.set("zh", forKey: "language")
        defaults.set("dark", forKey: "theme")
        let upgrade = Store(url: url, defaults: defaults)
        let backup = try Library.read(fixture)
        check(upgrade.library == backup && !upgrade.recovery, "v1.1 database and JSON restore agree")
        check(upgrade.zh && upgrade.scheme == .dark, "v1.1 UI preferences")
        check(
            upgrade.library.products.count == 2 && upgrade.current?.name == "Roadsprig study",
            "current product and original project name")
        check(upgrade.items.map(\.kind) == [.feedback, .idea, .spec, .metric], "all imported record types")
        let items = upgrade.items
        check(items[1].due?.timeIntervalSince1970 == 1_799_971_200, "v1.1 Unix timestamp remains unchanged")
        check(
            items[2].revisions.first?.id.uuidString == "12DA1800-0100-4000-8000-000000000006",
            "historical revision identity")
        check(items[1].links == [items[0].id, items[2].id] && items[0].links == [items[1].id], "v1.1 backlinks")
        check(items[1].rice == 480 && items[1].pinned && items[1].stage == .review, "score, pin and status")
        check(items[2].revisions.first?.body == "路芽 · Roadsprig", "original revision text")
        check(items[3].readings.map(\.value) == [40, 57.5] && items[3].target == 60, "historical measurements")
        check(upgrade.matches(items[0], "tongbufankui"), "legacy data indexed for Pinyin")
        upgrade.language = "en"
        check(upgrade.library == backup, "language switch preserves all user text")

        var spec = items[2]
        spec.body = "Check guest permissions."
        check(upgrade.save(spec), "can edit restored record")
        let restart = Store(url: url, defaults: defaults)
        check(restart.language == "en" && restart.theme == "dark", "preferences persisted after upgrade")
        check(
            restart.items[2].revisions.map(\.body) == [items[2].body, "路芽 · Roadsprig"],
            "new edits extend legacy history")
        check(restart.items[2].links == items[2].links, "legacy links survive the first write")
        check(try Library.read(restart.library.data(pretty: true)) == restart.library, "export upgraded data")
        restart.restorePrevious()
        check(restart.library == backup && restart.error == nil, "undo first edit across upgrade")
    }

    private static func seedLegacyDatabase(_ url: URL, data: Data) throws {
        var db: OpaquePointer?
        check(sqlite3_open(url.path, &db) == SQLITE_OK, "temporary v1.1 database")
        defer { sqlite3_close(db) }
        let schema = "CREATE TABLE library (id INTEGER PRIMARY KEY, data BLOB NOT NULL)"
        check(sqlite3_exec(db, schema, nil, nil, nil) == SQLITE_OK, "v1.1 schema")
        var insert: OpaquePointer?
        let sql = "INSERT INTO library (id, data) VALUES (41, ?)"
        check(sqlite3_prepare_v2(db, sql, -1, &insert, nil) == SQLITE_OK, "prepare legacy generation")
        defer { sqlite3_finalize(insert) }
        let inserted = data.withUnsafeBytes { bytes in
            guard sqlite3_bind_blob64(insert, 1, bytes.baseAddress, UInt64(bytes.count), nil) == SQLITE_OK
            else { return false }
            defer { sqlite3_clear_bindings(insert) }
            return sqlite3_step(insert) == SQLITE_DONE
        }
        check(inserted, "seed nonzero v1.1 generation")
    }
}
