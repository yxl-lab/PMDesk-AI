import AppKit
import SwiftUI

/// In-process UI tests for a logged-in macOS session. Events go only to this
/// test's hidden hosting view, never to the system mouse or other applications.
@main
@MainActor
struct PlanningChecks {
    struct Failure: Error, CustomStringConvertible {
        let description: String
        init(_ description: String) { self.description = description }
    }

    static func main() throws {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let scratch = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        let suite = "Planstrand.PlanningTests." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        for language in ["en", "zh"] {
            let url = scratch.appending(path: "\(language).sqlite")
            let store = Store(url: url, defaults: defaults)
            store.language = language
            guard store.add(Sample.product(zh: store.zh)) else { throw Failure("Sample setup failed") }
            let sample = store.items
            for kind in [Kind.idea, .milestone, .task, .metric] {
                let rows = sample.filter { $0.kind == kind }
                for width in [720.0, 1040.0, 1300.0] {
                    try exercise(kind, rows, store, width: width, dark: width == 1040)
                }
            }

            // Exercise the same payload handler as a SwiftUI drop without
            // moving the real mouse or opening a system drag session.
            let tasks = sample.filter { $0.kind == .task }
            guard let task = tasks.first(where: { $0.stage == .todo }) else {
                throw Failure("Need an open task in the sample")
            }
            let board = PlanningView(store: store, kind: .task, items: tasks)
            let token = board.dragToken(task)
            guard !board.dropTasks(["unrelated text"], into: .done),
                !board.dropTasks([token, token], into: .done),
                board.dropTasks([token], into: .review)
            else { throw Failure("Task drop validation failed") }
            let reopened = Store(url: url, defaults: defaults)
            guard reopened.items.count == sample.count + 1,
                reopened.items.first(where: { $0.id == task.id })?.stage == .review,
                reopened.items.last?.title == "Planning test",
                reopened.items.last?.stage == .active,
                reopened.items.last?.kind == .task
            else { throw Failure("Board draft did not survive reopening the store") }
            guard store.add(Product(name: "Restored copy", items: sample)),
                !board.dropTasks([token], into: .active),
                store.items == sample
            else { throw Failure("Task drag escaped the original product") }
            print(
                "PASS \(language) • 12 native renders, RICE sort, item navigation, task creation, drops and persistence"
            )
        }
    }

    static func exercise(_ kind: Kind, _ rows: [Item], _ store: Store, width: CGFloat, dark: Bool) throws {
        let name = "\(kind.rawValue) • \(store.language) • \(Int(width))"
        let frame = NSRect(x: 0, y: 0, width: width, height: 650)
        let page = PlanningView(store: store, kind: kind, items: rows)
            .frame(width: width, height: frame.height)
            .environment(\.locale, store.locale)
            .background(Color.paper)
        let host = NSHostingView(rootView: page)
        let window = NSWindow(contentRect: frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.contentView = host
        window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        defer { window.contentView = nil }
        host.layoutSubtreeIfNeeded()
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.1))

        guard let bitmap = host.bitmapImageRepForCachingDisplay(in: host.bounds) else {
            throw Failure("\(name) could not allocate a bitmap")
        }
        host.cacheDisplay(in: host.bounds, to: bitmap)
        guard let corner = bitmap.colorAt(x: 2, y: 2)?.usingColorSpace(.sRGB),
            (corner.brightnessComponent < 0.5) == dark
        else {
            throw Failure("\(name) rendered the wrong appearance")
        }
        // Only the compact layout is pinned to click coordinates. Wider views
        // exercise different column counts and the dedicated backlog status column.
        guard width == 720 else { return }

        func click(_ x: CGFloat, _ y: CGFloat) throws -> Item? {
            let point = NSPoint(x: x, y: frame.height - y)
            for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                guard
                    let event = NSEvent.mouseEvent(
                        with: type, location: point, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                        windowNumber: window.windowNumber, context: nil, eventNumber: 1, clickCount: 1, pressure: 1
                    )
                else { throw Failure("\(name) could not create mouse event") }
                if type == .leftMouseDown { host.mouseDown(with: event) } else { host.mouseUp(with: event) }
            }
            RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.1))
            defer { store.panel = nil }
            if case .edit(let draft) = store.panel { return draft }
            return nil
        }

        func expect(_ x: CGFloat, _ y: CGFloat, _ expected: Item?) throws {
            let actual = try click(x, y)
            guard let expected, expected.id == actual?.id else {
                throw Failure(
                    "\(name) at (\(x), \(y)) expected \(expected?.title ?? "missing fixture"), got \(actual?.title ?? "no editor")"
                )
            }
        }

        switch kind {
        case .idea:
            try expect(150, 115, rows.max { $0.rice < $1.rice })
            guard try click(625, 74) == nil else { throw Failure("Sort opened the editor") }
            try expect(150, 115, rows.min { $0.rice < $1.rice })
        case .milestone:
            try expect(120, 85, rows.first)
        case .task:
            for (stage, x) in zip(Stage.allCases, [90.0, 245.0, 416.0, 600.0]) {
                try expect(x, 116, rows.first { $0.stage == stage })
            }
            // The card's left gutter and metadata should also open the task.
            let first = rows.first { $0.stage == .todo }
            try expect(44, 111, first)
            try expect(84, 176, first)
            if !store.zh { try expect(85, 207, first) }
            guard var draft = try click(327, 75), draft.stage == .active, draft.kind == .task,
                draft.title.isEmpty, !rows.contains(where: { $0.id == draft.id })
            else { throw Failure("\(name) did not create a draft in the active lane") }
            draft.title = "Planning test"
            guard store.save(draft) else { throw Failure("Saving the new draft failed") }
        case .metric:
            try expect(120, 45, rows.first)
        default: throw Failure("Unexpected page")
        }
    }
}
