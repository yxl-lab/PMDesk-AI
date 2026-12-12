import SwiftUI

extension Color {
    static let workspaceAction = tone(0x284de7, 0x91b1ff)
    static let workspaceActionText = tone(0xffffff, 0x141f40)
}

struct PrimaryLabel: View {
    let title: String
    var icon = "plus"
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 11, weight: .bold))
            Text(title).lineLimit(1)
        }.font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Color.workspaceActionText).padding(.horizontal, 13).frame(height: 31)
            .background(Color.workspaceAction, in: RoundedRectangle(cornerRadius: 8))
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
                VStack(spacing: 0) {
                    Header(store: store)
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
                        Group {
                            if let kind = store.page {
                                CollectionView(store: store, kind: kind).id(kind)
                            } else {
                                Today(store: store)
                            }
                        }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea(.container, edges: .top)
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
                case .links: LinkExplorer(store: store)
                case .assistant:
                    AIAssistantView(zh: zh, context: "") { text in
                        store.afterDismiss { store.panel = .edit(Item(kind: .note, body: text)) }
                    }
                }
            }.environment(\.locale, store.locale).tint(.brandBlue)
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
        .tint(.brandBlue).environment(\.locale, store.locale)
    }
}

struct Sidebar: View {
    @ObservedObject var store: Store
    private var zh: Bool { store.zh }

    var body: some View {
        GeometryReader { bounds in
            // Keep every destination in reach on the smaller MacBook displays.
            let height = max(26, min(35, ((bounds.size.height - 232) / 13).rounded(.down)))
            VStack(spacing: 0) {
                productMenu.padding(.vertical, 9)
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        nav(nil, height)
                        group(zh ? "调研与发现" : "Discovery", [.feedback, .research, .competitor], height)
                        group(zh ? "规划与交付" : "Plan & ship", [.idea, .milestone, .task, .metric], height)
                        group(zh ? "知识库" : "Library", [.spec, .design, .decision, .meeting, .note], height)
                    }
                }
                Divider().padding(.vertical, 7)
                bottom(zh ? "AI 助手" : "AI assistant", "sparkles") { store.panel = .assistant }
                bottom(zh ? "设置与数据" : "Settings & data", "gearshape") { store.panel = .preferences }
            }
            .padding(.horizontal, 12).padding(.bottom, 11)
        }.background(Color.rail)
    }

    private var productMenu: some View {
        let name = store.current?.name ?? ""
        return Menu {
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
            Text(name).lineLimit(1)
        }
        .menuStyle(.borderlessButton).menuIndicator(.hidden)
        .frame(maxWidth: .infinity).frame(height: 35)
        .overlay {
            HStack(spacing: 10) {
                Text(String(name.prefix(1)).uppercased())
                    .font(.system(size: 12, weight: .semibold)).lineLimit(1)
                    .foregroundStyle(Color.paper).frame(width: 23, height: 23)
                    .background(Color.ink, in: RoundedRectangle(cornerRadius: 6))
                Text(name).lineLimit(1).font(.system(size: 14, weight: .semibold))
                Spacer(minLength: 0)
                Image(systemName: "chevron.down").font(.system(size: 10, weight: .medium))
            }.padding(.horizontal, 9).frame(maxHeight: .infinity)
                .foregroundStyle(Color.ink).background(Color.rail).allowsHitTesting(false)
        }
        .accessibilityLabel(zh ? "切换产品，当前为\(name)" : "Switch product, currently \(name)")
        .help(zh ? "切换或管理产品" : "Switch or manage products")
    }
    private func bottom(_ title: String, _ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon).frame(width: 17)
                Text(title).lineLimit(1)
                Spacer(minLength: 0)
            }.padding(.horizontal, 10).frame(height: 32).foregroundStyle(Color.dim)
        }.buttonStyle(HoverButton())
    }
    private func group(_ title: String, _ kinds: [Kind], _ height: CGFloat) -> some View {
        Group {
            Text(title).font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.dim)
                .padding(.leading, 10).padding(.top, height < 30 ? 8 : 14).padding(.bottom, 5)
            ForEach(kinds) { nav($0, height) }
        }
    }
    private func nav(_ kind: Kind?, _ height: CGFloat) -> some View {
        let selected = store.page == kind
        return Button {
            store.go(kind)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: kind?.icon ?? "calendar").font(.system(size: 14)).frame(width: 17)
                    .foregroundStyle(selected ? Color.accentInk : Color.dim)
                Text(kind?.name(zh) ?? (zh ? "今日" : "Today"))
                    .font(.system(size: height < 30 ? 13 : 14, weight: selected ? .semibold : .regular))
                    .lineLimit(1)
                Spacer(minLength: 0)
                if kind == .feedback {
                    let count = store.items.filter { $0.kind == .feedback && $0.stage == .todo }.count
                    if count > 0 {
                        Text(String(count)).font(.system(size: 12, weight: .medium)).monospacedDigit()
                    }
                }
            }.padding(.horizontal, 10).frame(height: height).foregroundStyle(selected ? Color.accentInk : Color.ink)
        }.buttonStyle(HoverButton(selected: selected))
            .accessibilityAddTraits(selected ? [.isSelected] : [])
    }
}

/// The same workspace can be hosted by a titled Mac window or a borderless
/// preview. Reserve space only when the native traffic lights are present.
private struct WindowButtons: NSViewRepresentable {
    @Binding var shown: Bool
    final class Probe: NSView {
        var report: ((Bool) -> Void)?
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let window else { return }
            let visible = window.standardWindowButton(.closeButton)?.isHidden == false
            DispatchQueue.main.async { [weak self] in self?.report?(visible) }
        }
    }
    func makeNSView(context: Context) -> Probe {
        let probe = Probe()
        probe.report = { shown = $0 }
        return probe
    }
    func updateNSView(_ view: Probe, context: Context) {}
}

struct Header: View {
    @ObservedObject var store: Store
    @State private var windowButtons = true
    private var zh: Bool { store.zh }

    var body: some View {
        HStack(spacing: 13) {
            BrandLockup(zh: zh, compact: true)
                .fixedSize().accessibilityElement(children: .combine)
            Spacer(minLength: 18)
            if !store.showSidebar {
                Text(store.current?.name ?? "").lineLimit(1).truncationMode(.middle)
            }
            Button {
                store.showSidebar.toggle()
            } label: {
                Label(zh ? "切换侧边栏" : "Toggle sidebar", systemImage: "sidebar.left")
                    .labelStyle(.iconOnly).font(.system(size: 15)).frame(width: 31, height: 31)
            }.buttonStyle(HoverButton()).help(zh ? "切换侧边栏 ⌃⌘S" : "Toggle sidebar ⌃⌘S")
            Button {
                store.panel = .links
            } label: {
                Label(Brand.traceLinks(zh), systemImage: "point.3.connected.trianglepath.dotted")
                    .frame(height: 31).padding(.horizontal, 6)
            }
            .buttonStyle(HoverButton()).fixedSize()
            .help(Brand.traceLinks(zh) + " ⇧⌘L")
            Button {
                store.panel = .palette
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "magnifyingglass")
                    Text(zh ? "搜索" : "Search")
                    Text("⌘ K").font(.system(size: 11, weight: .medium)).padding(.horizontal, 5).padding(.vertical, 2)
                        .card(4)
                }.frame(height: 31).padding(.horizontal, 7)
            }.buttonStyle(HoverButton()).fixedSize()
            HStack(spacing: 0) {
                Button {
                    store.create(store.page ?? .task)
                } label: {
                    PrimaryLabel(title: zh ? "新建" : "New")
                }.help((zh ? "新建" : "New ") + (store.page ?? .task).single(zh))
                Color.workspaceActionText.opacity(0.4).frame(width: 1, height: 15)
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
                        Image(systemName: "chevron.down").font(.system(size: 10, weight: .bold)).foregroundStyle(
                            Color.workspaceActionText
                        )
                        .frame(width: 20, height: 20).background(Color.workspaceAction, ignoresSafeAreaEdges: [])
                        .allowsHitTesting(false)
                    }
                    .accessibilityLabel(zh ? "更多新建选项" : "More creation options")
            }.fixedSize().background(Color.workspaceAction, in: RoundedRectangle(cornerRadius: 8))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain).foregroundStyle(Color.dim)
        .padding(.leading, windowButtons ? 89 : 22).padding(.trailing, 24).frame(height: 57)
        .background(Color.tone(0xfafbfd, 0x20242e))
        .background(WindowButtons(shown: $windowButtons).frame(width: 1, height: 1))
        .overlay(alignment: .bottom) { Color.hairline.frame(height: 1) }
    }
}
