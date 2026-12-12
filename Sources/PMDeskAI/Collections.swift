import SwiftUI

struct CollectionView: View {
    @ObservedObject var store: Store
    let kind: Kind
    @State private var tag = ""
    @State private var filter: Stage?
    @State private var compare = false
    @State private var allLibrary = false
    var zh: Bool { store.zh }
    var planning: Bool { [.idea, .milestone, .task, .metric].contains(kind) }
    var source: [Item] {
        store.items.filter { item in
            (kind == .note && allLibrary) || item.kind == kind
        }.sorted { a, b in
            if a.pinned != b.pinned { return a.pinned }
            return a.updated > b.updated
        }
    }
    var displayed: [Item] {
        source.filter {
            (tag.isEmpty || $0.tags.contains(tag)) && (filter == nil || filter == $0.stage)
                && store.matches($0, store.query)
        }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Text(kind.name(zh)).font(.system(size: 26, weight: .bold)).foregroundStyle(Color.ink)
                Text(String(displayed.count)).foregroundStyle(Color.dim).font(.system(size: 14, weight: .medium))
                Spacer()
                if kind == .competitor {
                    Toggle(zh ? "并排对比" : "Compare", isOn: $compare).toggleStyle(.button)
                }
                if kind == .note {
                    Toggle(zh ? "全部资料" : "All items", isOn: $allLibrary).toggleStyle(.button)
                        .onChange(of: allLibrary) {
                            tag = ""
                            filter = nil
                        }
                }
                HStack {
                    Image(systemName: "magnifyingglass").foregroundStyle(Color.dim)
                    TextField(zh ? "筛选…" : "Filter…", text: $store.query).textFieldStyle(.plain)
                    if !store.query.isEmpty {
                        Button {
                            store.query = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                        }.buttonStyle(.plain)
                    }
                }.padding(.horizontal, 10).frame(width: 180, height: 32).card(8)
            }.padding(.horizontal, 28).padding(.top, 23)
            if !planning && !source.isEmpty { filters }
            if displayed.isEmpty {
                ContentUnavailableView {
                    Label(
                        source.isEmpty ? (zh ? "还没有记录" : "Nothing here yet") : (zh ? "没有匹配项" : "No matches"),
                        systemImage: kind.icon)
                } description: {
                    Text(
                        source.isEmpty
                            ? (zh ? "从空白记录开始，或在编辑器里选择模板。" : "Start from scratch or choose a template in the editor.")
                            : (zh ? "尝试清除筛选条件。" : "Try clearing your filters."))
                } actions: {
                    if source.isEmpty {
                        Button(zh ? "新建" : "Create item") { store.create(kind) }.buttonStyle(.borderedProminent)
                    } else {
                        Button(zh ? "清除筛选" : "Clear filters") {
                            store.query = ""
                            tag = ""
                            filter = nil
                        }
                    }
                }
            } else if planning {
                PlanningView(store: store, kind: kind, items: displayed)
            } else if compare {
                comparison
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(displayed) { item in
                            RecordRow(store: store, item: item)
                            Divider()
                        }
                    }.padding(.horizontal, 28)
                }
            }
        }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    var filters: some View {
        let tags = Set(source.flatMap(\.tags)).sorted()
        return HStack(spacing: 12) {
            Menu {
                Button(zh ? "全部状态" : "All statuses") { filter = nil }
                ForEach(Stage.allCases) { s in Button(s.name(zh, kind)) { filter = s } }
            } label: {
                Label(
                    filter?.name(zh, kind) ?? (zh ? "全部状态" : "All statuses"),
                    systemImage: "line.3.horizontal.decrease.circle")
            }.fixedSize()
            Menu {
                Button(zh ? "全部标签" : "All tags") { tag = "" }
                ForEach(tags, id: \.self) { t in
                    Button(t + " (\(source.filter{$0.tags.contains(t)}.count))") { tag = t }
                }
            } label: {
                Label(tag.isEmpty ? (zh ? "全部标签" : "All tags") : tag, systemImage: "tag")
            }.fixedSize()
            Spacer()
            if kind == .feedback {
                Button(zh ? "批量导入…" : "Import CSV…") { store.load(csv: true) }
            }
        }.padding(.horizontal, 28).padding(.vertical, 17)
    }
    var comparison: some View {
        GeometryReader { geo in
            ScrollView([.horizontal, .vertical]) {
                HStack(alignment: .top, spacing: 14) {
                    ForEach(displayed) { item in
                        VStack(alignment: .leading, spacing: 14) {
                            Button {
                                store.open(id: item.id)
                            } label: {
                                Label(item.title, systemImage: "square.and.pencil").font(.headline)
                            }
                            .buttonStyle(.plain).foregroundStyle(Color.accentInk)
                            Text(item.source).foregroundStyle(Color.dim)
                            Divider()
                            ForEach(Array(item.body.components(separatedBy: "\n").enumerated()), id: \.offset) {
                                _, text in
                                if !text.isEmpty {
                                    Text(text.trimmingCharacters(in: CharacterSet(charactersIn: "# ")))
                                        .font(text.hasPrefix("#") ? .headline : .body).textSelection(.enabled)
                                }
                            }
                        }.padding(18).frame(width: max(275, (geo.size.width - 84) / 3), alignment: .leading).card()
                    }
                }.padding(.horizontal, 28)
            }
        }
    }
}

struct RecordRow: View {
    @ObservedObject var store: Store
    let item: Item
    var zh: Bool { store.zh }
    var next: Kind {
        switch item.kind {
        case .feedback, .research, .competitor: return .idea
        case .idea, .decision: return .spec
        case .spec, .meeting, .design: return .task
        default: return .decision
        }
    }
    var body: some View {
        HStack(spacing: 12) {
            Button {
                store.open(id: item.id)
            } label: {
                HStack(alignment: .top, spacing: 13) {
                    Image(systemName: item.kind.icon).font(.system(size: 16)).foregroundStyle(Color.accentInk)
                        .frame(width: 33, height: 33).background(Color.mist, in: RoundedRectangle(cornerRadius: 9))
                    VStack(alignment: .leading, spacing: 7) {
                        HStack(spacing: 7) {
                            if item.pinned { Image(systemName: "pin.fill").font(.caption).foregroundStyle(Color.accentInk) }
                            Text(item.title).lineLimit(1).font(.system(size: 14, weight: .semibold)).foregroundStyle(
                                Color.ink)
                            if !item.links.isEmpty {
                                Label(String(item.links.count), systemImage: "link").font(.caption).foregroundStyle(
                                    Color.dim
                                ).fixedSize()
                            }
                        }
                        if !item.body.isEmpty {
                            Text(
                                String(item.body.prefix(180)).replacingOccurrences(of: "\n", with: " ")
                                    .replacingOccurrences(of: "## ", with: "")
                            )
                            .lineLimit(1).foregroundStyle(Color.dim)
                        }
                        HStack(spacing: 9) {
                            if !item.source.isEmpty { Text(item.source).lineLimit(1) }
                            if !item.owner.isEmpty { Text(item.owner).lineLimit(1) }
                            ForEach(Array(item.tags.prefix(2).enumerated()), id: \.offset) { _, t in
                                Text("#" + t).lineLimit(1).foregroundStyle(Color.accentInk)
                            }
                            Text(item.updated.formatted(.dateTime.month(.abbreviated).day().locale(store.locale)))
                                .fixedSize()
                        }.font(.system(size: 11)).foregroundStyle(Color.dim)
                    }
                    Spacer()
                }.frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 16).padding(.leading, 4)
            }.buttonStyle(HoverButton())
            if item.kind == .spec {
                Button {
                    store.panel = .breakdown(item)
                } label: {
                    Label(zh ? "拆分任务" : "Plan tasks", systemImage: "checklist")
                }.buttonStyle(.plain).foregroundStyle(Color.accentInk)
            }
            Menu {
                ForEach(Stage.allCases) { stage in
                    Button(stage.name(zh, item.kind)) {
                        var changed = item
                        changed.stage = stage
                        store.save(changed)
                    }
                }
            } label: {
                Text(item.stage.name(zh, item.kind)).font(.system(size: 12, weight: .medium))
                    .foregroundStyle(item.stage == .done ? Color.accentInk : Color.dim)
            }.menuStyle(.borderlessButton).fixedSize()
            Menu {
                Button((zh ? "新建关联" : "Create linked ") + next.single(zh)) { store.create(next, from: item) }
                Button(zh ? "编辑与关联…" : "Edit & link…") { store.open(id: item.id) }
                Button(item.pinned ? (zh ? "取消置顶" : "Unpin") : (zh ? "置顶" : "Pin")) {
                    var changed = item
                    changed.pinned.toggle()
                    store.save(changed)
                }
            } label: {
                Image(systemName: "ellipsis").frame(width: 24, height: 20)
            }
            .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
        }
    }
}

struct Palette: View {
    @ObservedObject var store: Store
    @State private var query = ""
    @State private var position = 0
    @FocusState private var focus: Bool
    var zh: Bool { store.zh }
    struct Entry {
        let title: String
        let icon: String
        let hint: String
        let action: () -> Void
    }
    var entries: [Entry] {
        var results: [Entry] = []
        func add(_ title: String, _ icon: String, _ hint: String, _ action: @escaping () -> Void) {
            if SearchIndex(title + " " + hint).matches(query) {
                results.append(Entry(title: title, icon: icon, hint: hint, action: action))
            }
        }
        let recent = store.items.sorted { $0.updated > $1.updated }.filter { store.matches($0, query) }
        for item in recent.prefix(query.isEmpty ? 5 : 100) {
            results.append(
                Entry(title: item.title, icon: item.kind.icon, hint: item.kind.single(zh)) { store.open(id: item.id) })
        }
        let go = zh ? "前往" : "Go to"
        add(zh ? "今日" : "Today", "sun.max", go) { store.go(nil) }
        for kind in Kind.allCases {
            add(kind.name(zh), kind.icon, go) { store.go(kind) }
            add((zh ? "新建" : "New ") + kind.single(zh), "plus", zh ? "新建" : "Create") { store.create(kind) }
        }
        add(Brand.traceLinks(zh), "point.3.connected.trianglepath.dotted", "⇧ ⌘ L") { store.panel = .links }
        add(zh ? "AI 助手" : "AI assistant", "sparkles", zh ? "打开" : "Open") { store.panel = .assistant }
        add(zh ? "设置与数据" : "Settings & data", "gearshape", "⌘ ,") { store.panel = .preferences }
        return results
    }
    var body: some View {
        let options = entries
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "magnifyingglass").foregroundStyle(Color.dim)
                TextField(zh ? "输入关键词、拼音或命令…" : "Search this product or type a command…", text: $query)
                    .textFieldStyle(.plain).focused($focus).onSubmit { run(options, position) }
                Button("Esc") { store.panel = nil }.buttonStyle(.plain).foregroundStyle(Color.dim).keyboardShortcut(
                    .cancelAction)
            }.font(.system(size: 16)).padding(18)
            Divider()
            ScrollViewReader { scroll in
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(options.indices, id: \.self) { i in
                            Button {
                                run(options, i)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: options[i].icon).foregroundStyle(Color.accentInk).frame(width: 20)
                                    Text(options[i].title).lineLimit(1)
                                    Spacer()
                                    Text(options[i].hint).foregroundStyle(Color.dim).font(.caption)
                                }.padding(.horizontal, 12).frame(height: 36)
                            }.buttonStyle(HoverButton(selected: position == i)).id(i)
                        }
                        if options.isEmpty { Text(zh ? "没有匹配项" : "No matches").foregroundStyle(.secondary).padding() }
                    }.padding(9)
                }
                .onChange(of: position) { scroll.scrollTo(position) }
                .onChange(of: query) {
                    position = 0
                    scroll.scrollTo(0)
                }
            }
        }.frame(width: 575, height: 410).onAppear { focus = true }
            .onKeyPress(.downArrow) {
                position = min(max(0, options.count - 1), position + 1)
                return .handled
            }
            .onKeyPress(.upArrow) {
                position = max(0, position - 1)
                return .handled
            }
    }
    func run(_ options: [Entry], _ i: Int) {
        guard options.indices.contains(i) else { return }
        store.afterDismiss(options[i].action)
    }
}
