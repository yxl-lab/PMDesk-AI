import SwiftUI

struct LinkExplorer: View {
    @ObservedObject var store: Store
    private let graph: LinkPath
    @State private var start: UUID?
    @State private var end: UUID?
    @State private var copied = false
    private var zh: Bool { store.zh }

    init(store: Store) {
        self.store = store
        let graph = LinkPath(store.items)
        self.graph = graph
        _start = State(initialValue: graph.start)
        _end = State(initialValue: graph.end)
    }

    var body: some View {
        let path = graph.shortest(from: start, to: end)
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Label(Brand.traceLinks(zh), systemImage: "link")
                    .font(.headline).foregroundStyle(Color.accentInk)
                Text(store.current?.name ?? "").lineLimit(1).foregroundStyle(Color.dim)
                Spacer()
                Button(zh ? "完成" : "Done") { store.panel = nil }.keyboardShortcut(.cancelAction)
            }.padding(.horizontal, 22).frame(height: 54)
            Divider()
            HStack(spacing: 14) {
                Endpoint(store: store, name: zh ? "起点" : "From", selected: $start, other: end)
                Button {
                    (start, end) = (end, start)
                } label: {
                    Image(systemName: "arrow.left.arrow.right").frame(width: 26, height: 26)
                }.buttonStyle(.borderless).disabled(start == nil || end == nil)
                    .help(zh ? "交换起点和终点" : "Swap records")
                    .accessibilityLabel(zh ? "交换起点和终点" : "Swap records")
                Endpoint(store: store, name: zh ? "终点" : "To", selected: $end, other: start)
            }.padding(.vertical, 17).padding(.horizontal, 22).background(Color.mist)
            Divider()
            if path.isEmpty {
                VStack(spacing: 15) {
                    Image(systemName: "point.3.connected.trianglepath.dotted").font(.largeTitle).foregroundStyle(
                        Color.accentInk)
                    Text(
                        store.items.count < 2
                            ? (zh ? "需要至少两条记录" : "Add at least two records")
                            : (zh ? "这两条记录还没有关联" : "No path between these records")
                    ).font(.headline)
                    Text(zh ? "在记录详情中添加关联，或改选其他记录。" : "Link records in the editor or try another pair.")
                        .foregroundStyle(Color.dim)
                    if let start {
                        Button(zh ? "打开起点记录" : "Edit first record") { open(start) }
                    }
                }.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(path) { item in
                            HStack(spacing: 15) {
                                VStack(spacing: 0) {
                                    Rectangle().fill(item.id == start ? .clear : Color.accentInk.opacity(0.35)).frame(
                                        width: 2)
                                    Image(systemName: item.kind.icon).font(.system(size: 16, weight: .medium))
                                        .foregroundStyle(Color.accentInk).frame(width: 37, height: 37)
                                        .background(Color.activeRail, in: Circle())
                                    Rectangle().fill(item.id == end ? .clear : Color.accentInk.opacity(0.35)).frame(width: 2)
                                }
                                Button {
                                    open(item.id)
                                } label: {
                                    HStack(spacing: 15) {
                                        VStack(alignment: .leading, spacing: 5) {
                                            Text(metadata(item)).font(.callout).foregroundStyle(Color.accentInk).lineLimit(1)
                                            Text(item.title).font(.headline).foregroundStyle(Color.ink).lineLimit(1)
                                            if !item.summary.isEmpty {
                                                Text(item.summary).foregroundStyle(Color.dim).lineLimit(1)
                                            }
                                        }
                                        Spacer()
                                        Image(systemName: "arrow.up.right").foregroundStyle(Color.dim)
                                    }.padding(.horizontal, 15).frame(height: 78).card(10).contentShape(Rectangle())
                                }.buttonStyle(.plain)
                            }.frame(height: 88)
                        }
                    }.padding(.vertical, 10).padding(.horizontal, 24)
                }.id([start, end])
            }
            Divider()
            HStack {
                if !path.isEmpty {
                    Text(zh ? "最短路径 · \(path.count) 条记录" : "Shortest path · \(path.count) records")
                        .fontWeight(.medium).foregroundStyle(Color.accentInk)
                }
                Spacer()
                Button {
                    let text = path.map { "\($0.kind.single(zh)) · \($0.title)" }.joined(separator: "\n↓\n")
                    NSPasteboard.general.clearContents()
                    copied = NSPasteboard.general.setString(text, forType: .string)
                } label: {
                    Label(
                        copied ? (zh ? "已复制" : "Copied") : (zh ? "复制路径标题" : "Copy titles"),
                        systemImage: copied ? "checkmark" : "doc.on.doc")
                }.disabled(path.isEmpty)
            }.padding(.horizontal, 22).frame(height: 52)
        }
        .onChange(of: [start, end]) { copied = false }
        .frame(width: 790, height: min(608, (NSScreen.main?.visibleFrame.height ?? 768) - 70))
        .background(Color.paper)
    }

    private func open(_ id: UUID) { store.afterDismiss { store.open(id: id) } }
    private func metadata(_ item: Item) -> String {
        var parts = [item.kind.single(zh), item.stage.name(zh, item.kind)]
        if item.kind == .metric, let value = item.readings.last?.value {
            parts.append(value.measurement(store.locale) + item.unit)
            parts.append((zh ? "目标 " : "Goal ") + item.target.measurement(store.locale) + item.unit)
        } else if item.kind == .idea {
            parts.append("RICE " + item.rice.measurement(store.locale))
        } else if !item.source.isEmpty {
            parts.append(item.source)
        }
        if !item.owner.isEmpty { parts.append(item.owner) }
        return parts.joined(separator: " · ")
    }

    private struct Endpoint: View {
        @ObservedObject var store: Store
        let name: String
        @Binding var selected: UUID?
        let other: UUID?
        @State private var choosing = false
        @State private var query = ""
        @FocusState private var focus: Bool
        private var zh: Bool { store.zh }
        var body: some View {
            let item = store.items.first { $0.id == selected }
            Button {
                query = ""
                choosing = true
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(name).font(.caption).foregroundStyle(Color.dim)
                        Text(item?.title ?? (zh ? "选择记录" : "Choose record")).lineLimit(1).fontWeight(.medium)
                    }
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down").foregroundStyle(Color.dim)
                }.padding(.horizontal, 14).frame(maxWidth: .infinity, minHeight: 55).card(9)
                    .contentShape(Rectangle())
            }.buttonStyle(.plain).disabled(store.items.count < 2)
                .popover(isPresented: $choosing) {
                    let choices = store.items.filter { $0.id != other && store.matches($0, query.trimmed) }
                    VStack(spacing: 9) {
                        TextField(zh ? "搜索标题、正文或来源" : "Search titles, notes or sources", text: $query)
                            .focused($focus).textFieldStyle(.roundedBorder)
                            .onSubmit { if let first = choices.first { choose(first.id) } }
                        if choices.isEmpty {
                            Text(zh ? "没有匹配的记录" : "No matching records")
                                .foregroundStyle(Color.dim).frame(maxHeight: .infinity)
                        } else {
                            ScrollView {
                                LazyVStack(spacing: 2) {
                                    ForEach(choices) { record in
                                        Button {
                                            choose(record.id)
                                        } label: {
                                            HStack {
                                                Image(systemName: record.kind.icon).foregroundStyle(Color.accentInk).frame(
                                                    width: 20)
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(record.title).lineLimit(1)
                                                    Text(
                                                        [record.kind.single(zh), record.owner, record.source].filter {
                                                            !$0.isEmpty
                                                        }
                                                        .joined(separator: " · ")
                                                    ).font(.caption).foregroundStyle(Color.dim).lineLimit(1)
                                                }
                                                Spacer()
                                                if selected == record.id { Image(systemName: "checkmark") }
                                            }.padding(.horizontal, 8).frame(height: 44)
                                        }.buttonStyle(HoverButton(selected: selected == record.id))
                                    }
                                }
                            }.id(query)
                        }
                    }.padding(12).frame(width: 355, height: 305).onAppear { focus = true }
                        .onExitCommand { choosing = false }
                }
        }
        private func choose(_ id: UUID) {
            selected = id
            choosing = false
        }
    }
}
