import AppKit
import SwiftUI

@main struct Render {
    @MainActor static func main() throws {
        let app = NSApplication.shared
        app.setActivationPolicy(.prohibited)
        let folder = URL(fileURLWithPath: CommandLine.arguments[1])
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let temp = FileManager.default.temporaryDirectory.appending(path: "sprig-render-" + UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: temp) }
        let suite = "Roadsprig.tests." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = Store(url: temp.appending(path: "Library.sqlite"), defaults: defaults)
        func render<V: View>(
            _ view: V, _ name: String, width: CGFloat = 1180, height: CGFloat = 770, dark: Bool = false
        ) throws {
            let content = view.frame(width: width, height: height)
                .environment(\.colorScheme, dark ? .dark : .light)
                .environment(\.locale, store.locale)
                .defaultAppStorage(defaults)
            let host = NSHostingView(rootView: content)
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: width, height: height), styleMask: .borderless,
                backing: .buffered, defer: false)
            window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
            window.contentView = host
            host.layoutSubtreeIfNeeded()
            RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.12))
            host.displayIfNeeded()
            guard let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { fatalError() }
            host.cacheDisplay(in: host.bounds, to: rep)
            try rep.representation(using: .png, properties: [:])!.write(to: folder.appending(path: name + ".png"))
            print("Rendered", name, Int(width), Int(height))
            window.contentView = nil
        }
        store.language = "en"
        try render(Workspace(store: store), "welcome")
        store.language = "zh"
        try render(Workspace(store: store), "welcome-zh", width: 960, height: 640, dark: true)
        for zh in [false, true] {
            store.language = zh ? "zh" : "en"
            precondition(store.add(Sample.product(zh: zh)))
            let prefix = store.language + "-"
            try render(Workspace(store: store), prefix + "today")
            try render(Workspace(store: store), prefix + "today-dark", dark: true)
            try render(LinkExplorer(store: store), prefix + "links", width: 790, height: 608, dark: zh)
            try render(LinkExplorer(store: store), prefix + "links-alt", width: 790, height: 608, dark: !zh)
            try render(Workspace(store: store), prefix + "compact", width: 960, height: 640, dark: !zh)
            for kind in Kind.allCases {
                store.go(kind)
                try render(Workspace(store: store), prefix + kind.rawValue, dark: zh)
            }
            let root = store.items.first { $0.kind == .milestone }!
            try render(TraceView(store: store, root: root.id), prefix + "brief", width: 815, height: 610, dark: zh)
            let spec = store.items.first { $0.kind == .spec }!
            try render(
                TaskBreakdownView(store: store, source: spec), prefix + "tasks-preview", width: 798, height: 601,
                dark: zh)
            try render(EditorView(item: spec, store: store), prefix + "editor", width: 944, height: 648, dark: zh)
            try render(Preferences(store: store), prefix + "settings", width: 570, height: 500, dark: zh)
        }
    }
}
