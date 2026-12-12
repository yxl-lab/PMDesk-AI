import SwiftUI

struct PrimaryLabel: View {
    let title: String
    var icon = "plus"
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 11, weight: .bold))
            Text(title).lineLimit(1)
        }.font(.system(size: 13, weight: .semibold))
            .foregroundStyle(.white).padding(.horizontal, 13).frame(height: 31)
            .background(Color.sprig, in: RoundedRectangle(cornerRadius: 8))
    }
}

struct HoverButton: ButtonStyle {
    var selected = false
    @State private var hover = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.contentShape(Rectangle())
            .background(
                selected ? Color.activeRail : Color.primary.opacity(configuration.isPressed ? 0.1 : hover ? 0.05 : 0),
                in: RoundedRectangle(cornerRadius: 7)
            )
            .onHover { hover = $0 }
    }
}

extension View {
    func card(_ radius: CGFloat = 13) -> some View {
        self.background(Color.paper, in: RoundedRectangle(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).strokeBorder(Color.hairline))
    }
    func workAlert(_ store: Store) -> some View {
        modifier(WorkAlert(store: store))
    }
}
struct WorkAlert: ViewModifier {
    @ObservedObject var store: Store
    func body(content: Content) -> some View {
        content.alert(
            store.zh ? "操作未完成" : "Couldn’t complete the action",
            isPresented: Binding(get: { store.error != nil }, set: { if !$0 { store.error = nil } })
        ) {
            Button(store.zh ? "好" : "OK") { store.error = nil }
        } message: {
            Text(store.error ?? "")
        }
    }
}

struct Workspace: View {
    @ObservedObject var store: Store
    @AppStorage("railWidth") var width: Double = 210
    @State private var start: Double?
    var zh: Bool { store.zh }
    var body: some View {
        Group {
            if store.current == nil {
                Welcome(store: store)
            } else {
                HStack(spacing: 0) {
                    if store.showSidebar {
                        Sidebar(store: store).frame(width: width)
                            .overlay(alignment: .trailing) {
                                Rectangle().fill(Color.hairline).frame(width: 1)
                                    .padding(.horizontal, 3).contentShape(Rectangle()).offset(x: 3)
                                    .gesture(
                                        DragGesture(minimumDistance: 1, coordinateSpace: .global)
                                            .onChanged { v in
                                                if start == nil { start = width }
                                                width = min(248, max(181, (start ?? width) + v.translation.width))
                                            }.onEnded { _ in start = nil }
                                    )
                                    .onHover { if $0 { NSCursor.resizeLeftRight.push() } else { NSCursor.pop() } }
                            }
                    }
                    VStack(spacing: 0) {
                        Header(store: store)
                        if let kind = store.page {
                            CollectionView(store: store, kind: kind).id(kind)
                        } else {
                            Today(store: store)
                        }
                    }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.paper.ignoresSafeArea())
        .overlay(alignment: .bottom) {
            if let message = store.message {
                Text(message).padding(12).background(.regularMaterial, in: Capsule()).shadow(radius: 4).padding()
            }
        }
        .sheet(item: $store.panel) { panel in
            Group {
                switch panel {
                case .edit(let item): EditorView(item: item, store: store)
                case .breakdown(let source): TaskBreakdownView(store: store, source: source)
                case .trace(let id): TraceView(store: store, root: id)
                case .preferences: Preferences(store: store).workAlert(store)
                case .product(let edit): ProductForm(store: store, edit: edit).workAlert(store)
                case .palette: Palette(store: store)
                case .assistant:
                    AIAssistantView(zh: zh, context: "") { text in
                        store.afterDismiss { store.panel = .edit(Item(kind: .note, body: text)) }
                    }
                }
            }.environment(\.locale, store.locale).tint(.sprig)
        }
        .alert(
            zh ? "操作未完成" : "Couldn’t complete the action",
            isPresented: Binding(
                get: { store.error != nil && store.panel == nil }, set: { if !$0 { store.error = nil } })
        ) {
            Button(zh ? "好" : "OK") { store.error = nil }
        } message: {
            Text(store.error ?? "")
        }
        .tint(.sprig).environment(\.locale, store.locale)
    }
}

struct Sidebar: View {
    @ObservedObject var store: Store
    var zh: Bool { store.zh }
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 9) {
                SprigMark().frame(width: 27, height: 27)
                Text("Roadsprig").font(.system(size: 18, weight: .bold, design: .rounded)).foregroundStyle(Color.ink)
                Spacer()
            }.padding(.horizontal, 9).frame(height: 56)
            Menu {
                ForEach(store.library.products) { product in
                    Button {
                        store.select(product.id)
                    } label: {
                        if product.id == store.library.selection {
                            Label(product.name, systemImage: "checkmark")
                        } else {
                            Text(product.name)
                        }
                    }
                }
                Divider()
                Button(zh ? "编辑产品资料…" : "Edit product…") { store.panel = .product(true) }
                Button(zh ? "新建产品…" : "New product…") { store.panel = .product(false) }
            } label: {
                HStack(spacing: 9) {
                    Image(systemName: "square.stack.3d.up.fill").foregroundStyle(Color.leaf)
                    Text(store.current?.name ?? "").lineLimit(1).fontWeight(.medium)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down").font(.caption).foregroundStyle(.secondary)
                }.padding(.horizontal, 11).frame(height: 36).card(8)
            }.menuStyle(.borderlessButton).menuIndicator(.visible)
                .padding(.horizontal, 10).frame(height: 34).card(8)
                .padding(.bottom, 13)
            ScrollView {
                VStack(alignment: .leading, spacing: 1) {
                    nav(nil)
                    group(zh ? "发现" : "Discovery", [.feedback, .research, .competitor])
                    group(zh ? "规划与交付" : "Plan & ship", [.idea, .milestone, .task, .metric])
                    group(zh ? "知识库" : "Library", [.spec, .design, .decision, .meeting, .note])
                }
            }.scrollIndicators(.hidden)
            Divider().padding(.vertical, 7)
            bottom(zh ? "AI 助手" : "AI assistant", "sparkles") { store.panel = .assistant }
            bottom(zh ? "设置与数据" : "Settings & data", "gearshape") { store.panel = .preferences }
        }.padding(.horizontal, 12).padding(.bottom, 11).background(Color.rail.ignoresSafeArea())
    }
    func bottom(_ title: String, _ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon).frame(width: 17)
                Text(title)
                Spacer()
            }.padding(.horizontal, 10).frame(height: 32).foregroundStyle(Color.dim)
        }.buttonStyle(HoverButton())
    }
    func group(_ title: String, _ kinds: [Kind]) -> some View {
        Group {
            Text(title).font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.dim)
                .padding(.leading, 10).padding(.top, 14).padding(.bottom, 5)
            ForEach(kinds) { nav($0) }
        }
    }
    func nav(_ kind: Kind?) -> some View {
        let selected = store.page == kind
        return Button {
            store.go(kind)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: kind?.icon ?? "sun.max").font(.system(size: 14)).frame(width: 17)
                    .foregroundStyle(selected ? Color.leaf : Color.dim)
                Text(kind?.name(zh) ?? (zh ? "今日" : "Today")).font(
                    .system(size: 13, weight: selected ? .semibold : .regular))
                Spacer(minLength: 0)
                if kind == .feedback {
                    let count = store.items.filter { $0.kind == .feedback && $0.stage == .todo }.count
                    if count > 0 {
                        Text("\(count)").font(.system(size: 11, weight: .medium)).foregroundStyle(Color.leaf).padding(
                            .horizontal, 6
                        ).padding(.vertical, 2).background(Color.activeRail, in: Capsule())
                    }
                }
            }.padding(.horizontal, 10).frame(height: 31).foregroundStyle(selected ? Color.leaf : Color.ink)
        }.buttonStyle(HoverButton(selected: selected))
    }
}

struct Header: View {
    @ObservedObject var store: Store
    var zh: Bool { store.zh }
    var body: some View {
        HStack(spacing: 15) {
            Button {
                store.showSidebar.toggle()
            } label: {
                Image(systemName: "sidebar.left").font(.system(size: 15))
            }
            .help(zh ? "切换侧边栏" : "Toggle sidebar")
            Text(store.current?.name ?? "").lineLimit(1).truncationMode(.middle)
            Image(systemName: "chevron.right").font(.system(size: 9, weight: .medium))
            Text(store.page?.name(zh) ?? (zh ? "今日" : "Today")).lineLimit(1).foregroundStyle(Color.ink).fontWeight(
                .medium)
            Spacer()
            Button {
                store.panel = .palette
            } label: {
                HStack {
                    Image(systemName: "magnifyingglass")
                    Text(zh ? "搜索" : "Search")
                    Text("⌘ K").font(.system(size: 11, weight: .medium)).padding(.horizontal, 5).padding(.vertical, 2)
                        .card(4)
                }.frame(height: 31).padding(.horizontal, 7)
            }.buttonStyle(HoverButton())
            HStack(spacing: 0) {
                Button {
                    store.create(store.page ?? .task)
                } label: {
                    PrimaryLabel(title: zh ? "新建" : "New")
                }.help((zh ? "新建" : "New ") + (store.page ?? .task).single(zh))
                Color.white.opacity(0.4).frame(width: 1, height: 15)
                Menu {
                    ForEach(Kind.allCases) { kind in
                        Button {
                            store.create(kind)
                        } label: {
                            Label(kind.single(zh), systemImage: kind.icon)
                        }
                    }
                } label: {
                    Image(systemName: "chevron.down")
                }.menuStyle(.borderlessButton).menuIndicator(.hidden).frame(width: 27, height: 31)
                    .overlay {
                        Image(systemName: "chevron.down").font(.system(size: 10, weight: .bold)).foregroundStyle(.white)
                            .frame(width: 20, height: 20).background(Color.sprig).allowsHitTesting(false)
                    }
                    .accessibilityLabel(zh ? "更多新建选项" : "More creation options")
            }.background(Color.sprig, in: RoundedRectangle(cornerRadius: 8))
        }.buttonStyle(.plain).foregroundStyle(Color.dim).padding(.horizontal, 28).frame(height: 56)
            .overlay(alignment: .bottom) { Color.hairline.frame(height: 1) }
    }
}
