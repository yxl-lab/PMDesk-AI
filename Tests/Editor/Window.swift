import AppKit
import SwiftUI

private struct EditorTestRoot: View {
    @ObservedObject var store: Store

    var body: some View {
        Color.clear.frame(width: 1050, height: 690)
            .sheet(item: $store.panel) { panel in
                if case .edit(let item) = panel {
                    EditorView(item: item, store: store).environment(\.locale, store.locale)
                }
            }
    }
}

/// Opt-in test for a logged-in Mac. Clicks use the 944 × 648 English sheet's
/// layout. They go directly to this process's windows, never to the user's UI.
@MainActor
enum EditorWindowChecks {
    private struct Failure: LocalizedError {
        let errorDescription: String?
        init(_ reason: String) { errorDescription = reason }
    }

    private static func wait(for seconds: Double = 0.4) {
        RunLoop.current.run(until: Date().addingTimeInterval(seconds))
    }

    private static func click(_ window: NSWindow, x: CGFloat, fromTop y: CGFloat) throws {
        guard let content = window.contentView else { throw Failure("No content view") }
        let point = CGPoint(x: x, y: content.bounds.height - y)
        func event(_ type: NSEvent.EventType) -> NSEvent? {
            NSEvent.mouseEvent(with: type, location: point, modifierFlags: [],
                               timestamp: ProcessInfo.processInfo.systemUptime,
                               windowNumber: window.windowNumber, context: nil,
                               eventNumber: 1, clickCount: 1, pressure: type == .leftMouseDown ? 1 : 0)
        }
        guard let down = event(.leftMouseDown), let up = event(.leftMouseUp) else {
            throw Failure("Could not construct local button interaction")
        }
        NSApp.postEvent(up, atStart: true)
        window.sendEvent(down)
        while let next = NSApp.nextEvent(matching: .leftMouseUp, until: Date(), inMode: .default, dequeue: true) {
            window.sendEvent(next)
        }
        wait(for: 0.65)
    }

    private static func textView(_ view: NSView) -> NSTextView? {
        if let text = view as? NSTextView, !text.isFieldEditor { return text }
        for sub in view.subviews {
            if let text = textView(sub) { return text }
        }
        return nil
    }

    static func run(in scratch: URL) throws {
        _ = NSApplication.shared
        guard let screen = NSScreen.main, screen.visibleFrame.width >= 1050, screen.visibleFrame.height >= 732 else {
            throw Failure("Use a Mac with at least 1050 × 732 available points")
        }
        let suite = "RoadsprigEditor-\(UUID())"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = Store(url: scratch.appending(path: "Library.sqlite"), defaults: defaults)
        store.language = "en"
        guard store.add(Sample.product(zh: false)) else { throw Failure("Cannot add sample") }
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1050, height: 690),
                              styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
        window.contentView = NSHostingView(rootView: EditorTestRoot(store: store))
        window.center()
        window.orderBack(nil)
        defer { window.orderOut(nil) }
        wait()

        let idea = store.items.first { $0.kind == .idea }!
        store.open(id: idea.id)
        wait(for: 0.65)
        guard let sheet = window.attachedSheet, let root = sheet.contentView,
              let input = textView(root) else { throw Failure("No editor input") }
        let newText = "More evidence. 用户访谈 👤"
        input.insertText(newText, replacementRange: NSRange(location: 0, length: input.string.utf16.count))
        wait()
        guard EditorQuitGuard.unsaved[idea.id] != nil else { throw Failure("Missing quit guard") }
        try click(sheet, x: 885, fromTop: 620)
        guard window.attachedSheet == nil else { throw Failure("Save did not dismiss sheet") }
        guard EditorQuitGuard.unsaved.isEmpty else { throw Failure("Quit guard retained closed editor") }
        guard let saved = store.items.first(where: { $0.id == idea.id }) else { throw Failure("Item lost") }
        guard saved.body == newText else { throw Failure("Save did not persist text") }
        guard saved.revisions.first?.body == idea.body else { throw Failure("Save did not preserve history") }

        store.open(id: idea.id)
        wait(for: 0.65)
        guard let reopened = window.attachedSheet else { throw Failure("Cannot reopen") }
        try click(reopened, x: 690, fromTop: 23)
        guard let ai = reopened.attachedSheet else { throw Failure("Missing AI sheet") }
        try click(ai, x: 601, fromTop: 35)
        guard reopened.attachedSheet == nil else { throw Failure("Cannot close AI sheet") }
        try click(reopened, x: 773, fromTop: 23)
        guard let history = reopened.attachedSheet else { throw Failure("Missing history sheet") }
        try click(history, x: 646, fromTop: 28)
        guard reopened.attachedSheet == nil else { throw Failure("Cannot close history sheet") }
        try click(reopened, x: 800, fromTop: 416)
        wait()
        guard case .edit(let linked) = store.panel, linked.kind == .feedback,
              linked.links.contains(idea.id), window.attachedSheet != nil else {
            throw Failure("Could not follow link to original feedback")
        }
        print("Passed native editor changes, quit guard, revisions, AI and linked-sheet navigation")
    }
}
