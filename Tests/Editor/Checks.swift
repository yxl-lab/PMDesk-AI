import Foundation

@main
struct EditorChecks {
    @MainActor static func main() throws {
        precondition(Brand.name == "PMDesk AI")
        precondition(Brand.title(true) == "PMDesk AI ｜ 产品经理工作台")
        precondition(Brand.title(false) == "PMDesk AI ｜ Workspace for Product Managers")
        precondition(Brand.category(true) == "产品经理工作台")
        precondition(Brand.category(false) == "Workspace for Product Managers")
        let product = Sample.product(zh: false)
        for zh in [false, true] {
            var count = 0
            for kind in Kind.allCases {
                let entries = Templates.entries(for: kind, zh: zh)
                precondition(!entries.isEmpty)
                precondition(!entries.contains { $0.name.isEmpty || $0.body.isEmpty })
                precondition(Set(entries.map(\.name)).count == entries.count)
                precondition(entries.first?.body == Templates.body(for: kind, zh: zh))
                count += entries.count
            }
            print("Passed \(count) \(zh ? "Chinese" : "English") templates across \(Kind.allCases.count) record types")
        }
        precondition(Templates.body(for: .spec, zh: true).contains("埋点"))
        precondition(Templates.body(for: .spec, zh: false).contains("User stories"))

        let idea = product.items.first { $0.kind == .idea }!
        var figures = EditorFigures(idea, locale: Locale(identifier: "de_DE"))
        precondition(figures.applying(to: idea) == idea)
        figures.reach = "2400"
        figures.impact = "2"
        figures.confidence = "75"
        figures.effort = "4,5"
        precondition(figures.applying(to: idea)?.rice == 800)
        for invalid in ["inf", "NaN", "-1", "0", "1e9999", "", "abc"] {
            figures.effort = invalid
            precondition(figures.applying(to: idea) == nil)
        }
        figures.effort = "1"
        figures.confidence = "110"
        precondition(figures.applying(to: idea) == nil)
        figures.confidence = "100"
        figures.reach = "-1"
        precondition(figures.applying(to: idea) == nil)

        let metric = product.items.first { $0.kind == .metric }!
        var values = EditorFigures(metric, locale: Locale(identifier: "en_US"))
        values.reading = "-30.2"
        let withReading = values.applying(to: metric)
        precondition(withReading?.readings.last?.value == -30.2)
        precondition(withReading?.readings.count == metric.readings.count + 1)
        values.reading = "nan"
        precondition(values.applying(to: metric) == nil)
        print("Passed localized RICE and metric entry checks")

        if CommandLine.arguments.contains("--ui") {
            let scratch = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
            do {
                try EditorWindowChecks.run(in: scratch)
            } catch {
                print("Editor check failed. \(error.localizedDescription)")
                exit(1)
            }
        }
    }
}
