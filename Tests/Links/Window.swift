import AppKit
import SwiftUI

private struct Failure: Error, CustomStringConvertible {
    let description: String
    init(_ message: String) { description = message }
}

@main @MainActor
struct LinkWindowChecks {
    private static func wait(_ duration: TimeInterval) {
        RunLoop.main.run(until: Date(timeIntervalSinceNow: duration))
    }

    private static func expect(_ message: String, until condition: () -> Bool) throws {
        let deadline = ProcessInfo.processInfo.systemUptime + 3
        while !condition() {
            guard ProcessInfo.processInfo.systemUptime < deadline else { throw Failure(message) }
            wait(0.02)
        }
    }

    private static func checkCommand(_ store: Store) throws {
        let palette = Palette(store: store)
        let entries = palette.entries
        let title = store.zh ? "关联追踪" : "Trace links"
        guard let index = entries.firstIndex(where: { $0.title == title && $0.hint == "⇧ ⌘ L" }) else {
            throw Failure("Missing palette command or shortcut hint for \(title)")
        }
        store.panel = .palette
        palette.run(entries, index)
        try expect("Palette failed to show \(title)") { store.panel?.id == Panel.links.id }
    }

    // These are local AppKit events for this process's hidden window only. AppKit buttons
    // can track synchronously, so enqueue mouse-up before dispatching mouse-down.
    private static func click(_ window: NSWindow, x: CGFloat, fromTop y: CGFloat) throws {
        guard let content = window.contentView, y > 0, y < content.bounds.height - 60 else {
            throw Failure("Expected a control above the footer")
        }
        let point = CGPoint(x: x, y: content.bounds.height - y)
        func event(_ type: NSEvent.EventType) -> NSEvent? {
            NSEvent.mouseEvent(
                with: type, location: point, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: window.windowNumber, context: nil, eventNumber: 1, clickCount: 1,
                pressure: type == .leftMouseDown ? 1 : 0)
        }
        guard let down = event(.leftMouseDown), let up = event(.leftMouseUp) else {
            throw Failure("Could not construct mouse event")
        }
        NSApp.postEvent(up, atStart: true)
        window.sendEvent(down)
        while let next = NSApp.nextEvent(matching: .leftMouseUp, until: Date(), inMode: .default, dequeue: true) {
            next.window?.sendEvent(next)
        }
    }

    // The path and the filtered choices each have their own scroll view. The empty
    // states do not. Ignore any small scrolling field editors used by AppKit.
    private static func list(in view: NSView) -> NSScrollView? {
        if let list = view as? NSScrollView, list.bounds.height > 80 { return list }
        for child in view.subviews {
            if let list = list(in: child) { return list }
        }
        return nil
    }

    private static func choose(_ window: NSWindow, at x: CGFloat, excluding other: Item, selecting target: Item)
        throws
    {
        try click(window, x: x, fromTop: 98)
        func picker() -> NSWindow? {
            window.childWindows?.first { $0.isVisible && $0.firstResponder is NSTextView }
        }
        try expect("Missing search field for \(target.title)") { picker() != nil }
        guard let popover = picker(), let view = popover.contentView, let input = popover.firstResponder as? NSTextView
        else { throw Failure("Endpoint picker dismissed early") }
        popover.alphaValue = 0
        popover.ignoresMouseEvents = true
        try expect("No initial choices") { list(in: view) != nil }
        func search(_ title: String) {
            input.insertText(title, replacementRange: NSRange(location: 0, length: input.string.utf16.count))
        }
        search(other.title)
        try expect("Picker offered the opposite endpoint \(other.title)") { list(in: view) == nil }
        search(target.title)
        try expect("No result for \(target.title)") { list(in: view) != nil }
        guard let result = list(in: view) else { throw Failure("Missing search results") }
        let frame = result.convert(result.bounds, to: nil)
        try click(popover, x: frame.midX, fromTop: view.bounds.height - frame.maxY + 22)
        try expect("Selecting \(target.title) did not close the picker") { !popover.isVisible }
    }

    private static func exercisePath(_ window: NSWindow, store: Store) throws {
        guard let view = window.contentView, let feedback = store.items.first(where: { $0.kind == .feedback }),
            let idea = store.items.first(where: { $0.kind == .idea }),
            let research = store.items.first(where: { $0.kind == .research }), idea.links.contains(research.id)
        else { throw Failure("Expected the sample's feedback, research and linked idea") }
        let width = view.bounds.width
        // The sample initially traces feedback to a metric. Choose research → idea, then swap.
        try choose(window, at: width * 0.75, excluding: feedback, selecting: idea)
        try choose(window, at: width * 0.25, excluding: idea, selecting: research)
        try click(window, x: width / 2, fromTop: 98)
        wait(0.15)
        for (index, expected) in [idea, research].enumerated() {
            guard let path = list(in: view) else { throw Failure("The swapped path disappeared") }
            // The sheet is hosted directly, so we can exercise both cards on the same path.
            store.panel = .links
            let top = view.bounds.height - path.convert(path.bounds, to: nil).maxY
            try click(window, x: width / 2, fromTop: top + 10 + 88 * (CGFloat(index) + 0.5))
            try expect("Path card \(index + 1) did not open \(expected.title)") {
                guard case .edit(let opened) = store.panel else { return false }
                return opened.id == expected.id
            }
        }
    }

    private static func checkWindow(_ store: Store, defaults: UserDefaults, dark: Bool, linked: Bool) throws {
        let original = store.library
        let root = LinkExplorer(store: store).defaultAppStorage(defaults)
            .environment(\.locale, store.locale).environment(\.colorScheme, dark ? .dark : .light).tint(.brandBlue)
        let host = NSHostingView(rootView: root)
        let size = host.fittingSize
        let screenHeight = NSScreen.main?.visibleFrame.height ?? 768
        guard size.width == 790, size.height == min(608, screenHeight - 70) else {
            throw Failure("Unexpected sheet size \(size)")
        }
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size), styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        defer {
            window.orderOut(nil)
            window.contentView = nil
            window.close()
            store.panel = nil
        }
        window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        window.alphaValue = 0
        window.ignoresMouseEvents = true
        window.contentView = host
        window.center()
        window.orderBack(nil)
        host.layoutSubtreeIfNeeded()
        wait(0.12)
        guard let image = host.bitmapImageRepForCachingDisplay(in: host.bounds) else {
            throw Failure("Could not render sheet")
        }
        host.cacheDisplay(in: host.bounds, to: image)
        guard let paper = image.colorAt(x: 2, y: 2)?.usingColorSpace(.sRGB), paper.alphaComponent > 0.9,
            dark ? paper.brightnessComponent < 0.4 : paper.brightnessComponent > 0.8
        else { throw Failure("Missing or incorrect \(dark ? "dark" : "light") background") }
        guard (list(in: host) != nil) == linked else { throw Failure("Unexpected path or empty state") }
        if linked && dark == store.zh {
            try exercisePath(window, store: store)
        }
        guard store.library == original else { throw Failure("Tracing modified the product") }
    }

    private static func run() throws {
        _ = NSApplication.shared.setActivationPolicy(.prohibited)
        // App.swift is excluded to avoid launching the real app. Check its menu registration
        // statically and execute the production palette action below.
        let source = try String(contentsOfFile: "Sources/PMDeskAI/App.swift", encoding: .utf8)
            .filter { !$0.isWhitespace }
        guard
            [".command,.shift", ".shift,.command"].contains(where: {
                source.contains("store.panel=.links}.keyboardShortcut(\"l\",modifiers:[\($0)])")
            })
        else { throw Failure("Missing ⇧⌘L registration for Trace links") }

        let directory = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        let suite = "PMDeskAI.LinkWindow." + UUID().uuidString
        guard let defaults = UserDefaults(suiteName: suite) else { throw Failure("No isolated defaults") }
        defer { defaults.removePersistentDomain(forName: suite) }
        for zh in [false, true] {
            let store = Store(url: directory.appending(path: "\(UUID()).sqlite"), defaults: defaults)
            store.language = zh ? "zh" : "en"
            let pair = Product(
                name: "Pair", items: [Item(kind: .idea, title: "Oriole"), Item(kind: .feedback, title: "Wren")])
            for product in [Product(name: "Empty"), pair, Sample.product(zh: zh)] {
                guard store.add(product) else { throw Failure("Could not add \(product.name)") }
                let linked = product.items.contains { !$0.links.isEmpty }
                if linked { try checkCommand(store) }
                for dark in [false, true] {
                    store.panel = .links
                    try checkWindow(store, defaults: defaults, dark: dark, linked: linked)
                }
            }
        }
    }

    static func main() {
        // A synchronous AppKit event tracker can block the main run loop.
        DispatchQueue.global().asyncAfter(deadline: .now() + 45) {
            FileHandle.standardError.write(Data("FAIL: Trace links window test timed out\n".utf8))
            _exit(124)
        }
        do {
            try run()
            print(
                "Passed Trace links: 12 bilingual light/dark layouts, palette, shortcut registration, endpoint search, duplicate exclusion, swap and open"
            )
        } catch {
            print("FAIL: Trace links: \(error)")
            exit(1)
        }
    }
}
