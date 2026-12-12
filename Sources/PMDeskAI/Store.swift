import SwiftUI
import UniformTypeIdentifiers

enum Panel: Identifiable {
    case edit(Item)
    case preferences, palette, links
    case product(Bool)
    case assistant
    case trace(UUID)
    case breakdown(Item)
    var id: String {
        switch self {
        case .edit(let item): return item.id.uuidString
        case .preferences: return "preferences"
        case .palette: return "palette"
        case .links: return "links"
        case .product: return "product"
        case .assistant: return "assistant"
        case .trace: return "trace"
        case .breakdown: return "breakdown"
        }
    }
}

@MainActor
final class Store: ObservableObject {
    @Published private(set) var library = Library()
    @Published var page: Kind? = nil
    @Published var panel: Panel?
    @Published var error: String?
    @Published var message: String?
    @Published var query = ""
    @Published var language: String { didSet { defaults.set(language, forKey: "language") } }
    @Published var theme: String { didSet { defaults.set(theme, forKey: "theme") } }
    @Published var showSidebar = true
    @Published var recovery = false
    private let defaults: UserDefaults
    private var vault: Vault?
    private var index: [UUID: (raw: String, key: SearchIndex)] = [:]
    private let kinds = Dictionary(
        uniqueKeysWithValues: Kind.allCases.map { ($0, SearchIndex($0.name(true) + " " + $0.name(false))) })
    var zh: Bool {
        language == "zh" || (language == "auto" && Locale.preferredLanguages.first?.hasPrefix("zh") == true)
    }
    var locale: Locale {
        var components = Locale.Components(locale: .current)
        components.languageComponents = Locale.Language.Components(identifier: zh ? "zh-Hans" : "en")
        components.region = Locale.current.region
        return Locale(components: components)
    }
    var scheme: ColorScheme? { theme == "auto" ? nil : theme == "dark" ? .dark : .light }
    var current: Product? { library.current }
    var items: [Item] { current?.items ?? [] }
    var available: Bool { current != nil && panel == nil }
    // Shared with Roadsprig 1.x so an upgrade opens the existing library in place.
    static let folder = URL.applicationSupportDirectory.appending(path: "Roadsprig", directoryHint: .isDirectory)

    static let databaseURL = folder.appending(path: "Library.sqlite")

    init(url: URL? = nil, defaults: UserDefaults = .standard) {
        self.defaults = defaults
        language = defaults.string(forKey: "language") ?? "auto"
        theme = defaults.string(forKey: "theme") ?? "auto"
        do {
            let db = try Vault(url: url ?? Self.databaseURL)
            vault = db
            library = try db.read()
            reindex()
        } catch {
            recovery = true
            self.error = error.localizedDescription
        }
    }
    private func reindex() {
        index = Dictionary(
            uniqueKeysWithValues: items.map { item in
                let text = [item.title, item.source, item.owner, item.tags.joined(separator: " "), item.body].joined(
                    separator: " ")
                if let cached = index[item.id], cached.raw == text { return (item.id, cached) }
                return (item.id, (raw: text, key: SearchIndex(text)))
            })
    }
    func matches(_ item: Item, _ q: String) -> Bool {
        guard let entry = index[item.id] else { return false }
        return q.isEmpty || entry.key.matches(q) || kinds[item.kind]?.matches(q) == true
    }
    func go(_ kind: Kind?) {
        query = ""
        page = kind
    }
    func open(id: UUID) {
        if let i = items.first(where: { $0.id == id }) { panel = .edit(i) }
    }
    func create(_ kind: Kind, from parent: Item? = nil, stage: Stage = .todo, tags: [String] = []) {
        var draft = Item(kind: kind, stage: stage, tags: tags)
        if let parent {
            draft.title = parent.title
            draft.links = [parent.id]
            if kind == .task && parent.kind == .spec {
                let releases = items.filter {
                    $0.kind == .milestone && $0.stage != .done && parent.links.contains($0.id)
                }
                if releases.count == 1 { draft.links.append(releases[0].id) }
            }
            draft.tags = parent.tags
            draft.body = Templates.body(for: kind, zh: zh)
            if !parent.body.trimmed.isEmpty && [.feedback, .research, .idea, .meeting, .decision].contains(parent.kind)
            {
                draft.body +=
                    "\n\n## " + (zh ? "来源摘录" : "Source excerpt") + "\n> "
                    + String(parent.body.prefix(800)).replacingOccurrences(of: "\n", with: "\n> ")
            }
        }
        panel = .edit(draft)
    }
    func afterDismiss(_ action: @escaping () -> Void) {
        panel = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) { action() }
    }
    @discardableResult
    private func commit(_ mutate: (inout Library) throws -> Void) -> Bool {
        do {
            guard let vault else { throw LibraryError.invalid }
            var copy = library
            try mutate(&copy)
            try vault.write(copy)
            library = copy
            reindex()
            recovery = false
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
    @discardableResult func save(_ item: Item) -> Bool { commit { try $0.upsert(item) } }
    @discardableResult func saveTasks(_ tasks: [Item]) -> Bool {
        commit { snapshot in
            var ids = Set(items.map(\.id))
            guard !tasks.isEmpty else { throw LibraryError.invalid }
            for task in tasks {
                guard task.kind == .task, ids.insert(task.id).inserted else { throw LibraryError.invalid }
                try snapshot.upsert(task)
            }
        }
    }
    @discardableResult func delete(_ item: Item) -> Bool { commit { $0.delete(item.id) } }
    @discardableResult func add(_ product: Product) -> Bool {
        let ok = commit { $0.add(product) }
        if ok { go(nil) }
        return ok
    }
    func changeProduct(_ product: Product) -> Bool { commit { $0.update(product) } }
    func select(_ id: UUID) {
        if id != library.selection, commit({ $0.selection = id }) { go(nil) }
    }
    func removeCurrent() -> Bool {
        let ok = commit { lib in
            lib.products.removeAll { $0.id == library.selection }
            lib.selection = lib.products.first?.id
        }
        if ok { go(nil) }
        return ok
    }
    func restorePrevious() {
        guard let vault else {
            error = zh ? "数据库无法打开，请检查磁盘空间和文件权限。" : "Can’t open the database. Check free space and folder permissions."
            return
        }
        if commit({ $0 = try vault.read(previous: true) }) {
            go(nil)
            panel = nil
            notify(zh ? "已恢复上一次保存前的数据" : "Restored the previous library")
        }
    }
    func notify(_ text: String) {
        message = text
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            if self?.message == text { self?.message = nil }
        }
    }
    func export(csv: Bool) {
        let dialog = NSSavePanel()
        dialog.allowedContentTypes = [csv ? .commaSeparatedText : .json]
        dialog.nameFieldStringValue = csv ? "\(Brand.name).csv" : "\(Brand.name)-\(Date.now.ISO8601Format().prefix(10)).json"
        guard dialog.runModal() == .OK, let url = dialog.url else { return }
        do {
            if csv, let current {
                try CSV.export(current).write(to: url, atomically: true, encoding: .utf8)
            } else {
                try library.data(pretty: true).write(to: url, options: .atomic)
            }
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } catch { self.error = error.localizedDescription }
    }
    func load(csv: Bool) {
        guard !recovery else {
            error = LibraryError.invalid.localizedDescription
            return
        }
        let dialog = NSOpenPanel()
        dialog.allowedContentTypes = csv ? [.commaSeparatedText, .plainText] : [.json]
        dialog.allowsMultipleSelection = false
        guard dialog.runModal() == .OK, let url = dialog.url else { return }
        do {
            if csv, let current {
                let updated = try CSV.ingest(String(contentsOf: url, encoding: .utf8), into: current)
                if changeProduct(updated) {
                    panel = nil
                    notify(zh ? "已导入 CSV" : "CSV imported")
                }
            } else {
                var restored = try Library.read(Data(contentsOf: url))
                guard !restored.products.isEmpty else { throw LibraryError.invalid }
                // Import as separate projects. Never overwrite the user's current library.
                let selected = restored.selection
                for i in restored.products.indices {
                    let wasSelected = restored.products[i].id == selected
                    if library.products.contains(where: { $0.id == restored.products[i].id }) {
                        restored.products[i].id = UUID()
                        restored.products[i].name += zh ? "（恢复）" : " (restored)"
                    }
                    if wasSelected { restored.selection = restored.products[i].id }
                }
                if commit({ lib in
                    lib.products += restored.products
                    lib.selection = restored.selection
                }) {
                    panel = nil
                    go(nil)
                    notify(zh ? "备份已作为独立产品导入" : "Imported the backup as separate products")
                }
            }
        } catch { self.error = error.localizedDescription }
    }
}
