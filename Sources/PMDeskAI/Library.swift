import Foundation
import SQLite3

enum LibraryError: LocalizedError {
    case invalid, conflict
    case storage(String)
    var errorDescription: String? {
        switch self {
        case .invalid: return "The library is invalid or requires a newer version. / 数据无效或需要新版应用。"
        case .conflict: return "Another window changed this library. Reopen \(Brand.name). / 产品库已在其他窗口修改，请重新打开「\(Brand.name)」。"
        case .storage(let detail): return detail
        }
    }
}

struct Library: Codable, Equatable {
    var version = 1
    var products: [Product] = []
    var selection: UUID?
    var current: Product? { products.first(where: { $0.id == selection }) }
    mutating func add(_ product: Product) {
        products.append(product)
        selection = product.id
    }
    mutating func update(_ product: Product) {
        if let index = products.firstIndex(where: { $0.id == product.id }) { products[index] = product }
    }

    /// Edges are undirected within a single product. History stores text, not graph mutations.
    mutating func upsert(_ item: Item, now: Date = Date()) throws {
        guard var product = current else { throw LibraryError.invalid }
        var next = item
        next.title = item.title.trimmingCharacters(in: .whitespacesAndNewlines)
        next.updated = now
        next.readings.sort { $0.date < $1.date }
        let links = Set(item.links)
        guard !links.contains(item.id), links.isSubset(of: Set(product.items.map(\.id))) else {
            throw LibraryError.invalid
        }
        for i in product.items.indices {
            let has = product.items[i].links.contains(item.id)
            let wants = links.contains(product.items[i].id)
            if wants && !has { product.items[i].links.append(item.id) }
            if has && !wants { product.items[i].links.removeAll { $0 == item.id } }
        }
        if let i = product.items.firstIndex(where: { $0.id == item.id }) {
            let old = product.items[i]
            next.revisions = old.revisions
            if old.title != next.title || old.body != next.body {
                next.revisions.insert(Revision(date: old.updated, title: old.title, body: old.body), at: 0)
            }
            product.items[i] = next
        } else {
            product.items.append(next)
        }
        update(product)
    }
    mutating func delete(_ id: UUID) {
        guard var product = current else { return }
        product.items.removeAll { $0.id == id }
        for i in product.items.indices { product.items[i].links.removeAll { $0 == id } }
        update(product)
    }

    func validate() throws {
        guard version == 1, (products.isEmpty && selection == nil) || current != nil,
            Set(products.map(\.id)).count == products.count
        else { throw LibraryError.invalid }
        for product in products {
            guard !product.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw LibraryError.invalid
            }
            var edges: [UUID: Set<UUID>] = [:]
            for item in product.items {
                guard edges[item.id] == nil, !item.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                    !item.links.contains(item.id), Set(item.links).count == item.links.count,
                    Set(item.revisions.map(\.id)).count == item.revisions.count,
                    item.reach >= 0, item.impact >= 0, (0...100).contains(item.confidence),
                    item.effort > 0, item.rice.isFinite, abs(item.target) <= 1e100,
                    item.readings.allSatisfy({ abs($0.value) <= 1e100 })
                else { throw LibraryError.invalid }
                edges[item.id] = Set(item.links)
            }
            for (id, related) in edges {
                for link in related where edges[link]?.contains(id) != true { throw LibraryError.invalid }
            }
        }
    }
    func data(pretty: Bool = false) throws -> Data {
        try validate()
        let encoder = JSONEncoder()
        if pretty { encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes] }
        encoder.dateEncodingStrategy = .secondsSince1970
        return try encoder.encode(self)
    }
    static func read(_ data: Data) throws -> Library {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        var result = try decoder.decode(Library.self, from: data)
        try result.validate()
        for p in result.products.indices {
            for i in result.products[p].items.indices where !result.products[p].items[i].readings.isEmpty {
                result.products[p].items[i].readings.sort { $0.date < $1.date }
            }
        }
        return result
    }
}

/// One atomic SQLite transaction per explicit save. A generation guards against two running copies.
final class Vault {
    private var db: OpaquePointer?
    private var generation: Int64 = 0
    init(url: URL) throws {
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(), withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700])
        guard sqlite3_open(url.path, &db) == SQLITE_OK else { throw failure }
        sqlite3_busy_timeout(db, 1500)
        try execute("CREATE TABLE IF NOT EXISTS library (id INTEGER PRIMARY KEY, data BLOB NOT NULL)")
    }
    deinit { sqlite3_close(db) }
    private var failure: LibraryError { .storage(String(cString: sqlite3_errmsg(db))) }
    private func execute(_ query: String) throws {
        guard sqlite3_exec(db, query, nil, nil, nil) == SQLITE_OK else { throw failure }
    }
    private func prepare(_ query: String) throws -> OpaquePointer {
        var s: OpaquePointer?
        guard sqlite3_prepare_v2(db, query, -1, &s, nil) == SQLITE_OK, let s else { throw failure }
        return s
    }
    func read(previous: Bool = false) throws -> Library {
        let s = try prepare("SELECT id,data FROM library ORDER BY id DESC LIMIT 1 OFFSET \(previous ? 1 : 0)")
        defer { sqlite3_finalize(s) }
        switch sqlite3_step(s) {
        case SQLITE_DONE:
            if previous { throw LibraryError.invalid }
            generation = 0
            return Library()
        case SQLITE_ROW:
            if !previous { generation = sqlite3_column_int64(s, 0) }
            guard let bytes = sqlite3_column_blob(s, 1) else { throw LibraryError.invalid }
            return try Library.read(Data(bytes: bytes, count: Int(sqlite3_column_bytes(s, 1))))
        default: throw failure
        }
    }
    func write(_ value: Library) throws {
        let data = try value.data()
        try execute("BEGIN IMMEDIATE")
        do {
            let s = try prepare(
                "INSERT INTO library (id,data) SELECT ?, ? WHERE COALESCE((SELECT MAX(id) FROM library),0)=?")
            defer { sqlite3_finalize(s) }
            sqlite3_bind_int64(s, 1, generation + 1)
            sqlite3_bind_int64(s, 3, generation)
            let rc = data.withUnsafeBytes { ptr -> Int32 in
                guard sqlite3_bind_blob64(s, 2, ptr.baseAddress, UInt64(ptr.count), nil) == SQLITE_OK else {
                    return SQLITE_ERROR
                }
                return sqlite3_step(s)
            }
            guard rc == SQLITE_DONE else { throw failure }
            guard sqlite3_changes(db) == 1 else { throw LibraryError.conflict }
            try execute("DELETE FROM library WHERE id < \(generation)")
            try execute("COMMIT")
            generation += 1
        } catch {
            try? execute("ROLLBACK")
            throw error
        }
    }
}

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
    var searchKey: String {
        folding(
            options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive],
            locale: Locale(identifier: "en_US_POSIX")
        )
        .lowercased().filter { !$0.isWhitespace }
    }
}

struct SearchIndex {
    private var text: String
    private var phonetics: String
    init(_ value: String) {
        text = value.searchKey
        if value.unicodeScalars.contains(where: { $0.value >= 0x3400 && $0.value <= 0x9fff }),
            let latin = value.applyingTransform(.mandarinToLatin, reverse: false)
        {
            phonetics =
                latin.searchKey + " "
                + String(latin.split(whereSeparator: \.isWhitespace).compactMap(\.first)).searchKey
        } else {
            phonetics = ""
        }
    }
    func matches(_ query: String) -> Bool {
        let q = query.searchKey
        return q.isEmpty || text.contains(q) || phonetics.contains(q)
    }
}
