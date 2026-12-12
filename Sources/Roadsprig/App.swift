import SwiftUI

@main
struct PlanstrandApp: App {
    @NSApplicationDelegateAdaptor(EditorQuitGuard.self) private var quitGuard
    @StateObject private var store = Store()
    var body: some Scene {
        Window(PlanstrandIdentity.title(store.zh), id: "workspace") {
            Workspace(store: store)
                .frame(minWidth: 960, minHeight: 640)
                .preferredColorScheme(store.scheme)
                .tint(Color.sprig)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1210, height: 790)
        .commands { WorkCommands(store: store) }
    }
}

struct WorkCommands: Commands {
    @ObservedObject var store: Store
    var body: some Commands {
        CommandGroup(replacing: .appSettings) {
            Button(store.zh ? "设置…" : "Settings…") { store.panel = .preferences }
                .keyboardShortcut(",").disabled(store.panel != nil || store.recovery)
        }
        CommandGroup(replacing: .newItem) {
            Button(store.zh ? "新建记录" : "New item") { store.create(store.page ?? .task) }
                .keyboardShortcut("n").disabled(!store.available)
            Button(store.zh ? "记录反馈" : "Capture feedback") { store.create(.feedback) }
                .keyboardShortcut("f", modifiers: [.command, .shift]).disabled(!store.available)
            Button(store.zh ? "主线追踪" : "Trace links") { store.panel = .links }
                .keyboardShortcut("l", modifiers: [.command, .shift]).disabled(!store.available)
            Button(store.zh ? "搜索与命令" : "Search & commands") { store.panel = .palette }
                .keyboardShortcut("k").disabled(!store.available)
        }
        CommandMenu(store.zh ? "前往" : "Go") {
            Button(store.zh ? "今日" : "Today") { store.go(nil) }.keyboardShortcut("1").disabled(!store.available)
            ForEach(Array([Kind.feedback, .idea, .milestone, .task, .metric, .spec].enumerated()), id: \.offset) {
                offset, kind in
                Button(kind.name(store.zh)) { store.go(kind) }
                    .keyboardShortcut(KeyEquivalent(Character(String(offset + 2)))).disabled(!store.available)
            }
            Divider()
            Button(store.zh ? "切换侧边栏" : "Toggle sidebar") { store.showSidebar.toggle() }
                .keyboardShortcut("s", modifiers: [.command, .control]).disabled(!store.available)
        }
    }
}
