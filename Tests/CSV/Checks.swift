import Foundation

@main
struct CSVChecks {
    private static var count = 0
    static func check(_ condition: Bool, _ description: String) {
        guard condition else { fatalError("FAILED: " + description) }
        count += 1
    }

    static func main() throws {
        let original = Product(name: "Project")
        // Frozen v1.1.0 export of the synthetic product in Tests/Core/Fixtures, normalized to LF.
        let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appending(path: "Fixtures/product-v1.1.0.csv")
        let legacy = try String(contentsOf: fixture, encoding: .utf8)
        let imported = try CSV.ingest(legacy, into: original)
        check(imported.items.map(\.kind) == [.feedback, .idea, .spec, .metric], "v1.1 CSV record kinds")
        check(imported.items[0].body == "The label said \"Roadsprig\", twice.\n是在路芽里看到的。", "unmodified quotes")
        check(imported.items[1].stage == .review && imported.items[1].rice == 480, "v1.1 RICE and stage")
        check(imported.items[3].readings.map(\.value) == [40, 57.5], "v1.1 CSV metric aggregation")
        // Compare the exported bytes to the file on disk. Foundation's text reader can
        // consume a UTF-8 BOM during import. The exported spreadsheet must still include it.
        let fixtureBytes = try Data(contentsOf: fixture)
        let roundTrip = Data(CSV.export(imported).replacingOccurrences(of: "\r\n", with: "\n").utf8)
        if fixtureBytes != roundTrip {
            let offset = zip(fixtureBytes, roundTrip).prefix(while: { $0 == $1 }).count
            fatalError("Legacy CSV differs at byte \(offset), expected \(fixtureBytes.count) bytes, got \(roundTrip.count)")
        }
        check(roundTrip.starts(with: [0xef, 0xbb, 0xbf]), "UTF-8 BOM after a legacy round trip")
        let csv =
            "\u{feff}title,body,source,tags,owner,due,extra\r\n"
            + "\"Quotes, commas\",\"One \"\"quote\"\"\r\n二\",Inbox,\"UX,Setup\",Mae,2024-02-29,✓\r\n" + "Second,,,,,,"
        let product = try CSV.ingest(csv, into: original)
        let first = product.items[0]
        check(product.items.count == 2 && first.kind == .feedback, "BOM, default feedback, EOF")
        check(first.title == "Quotes, commas" && first.body == "One \"quote\"\r\n二", "quoted multiline")
        check(first.tags == ["UX", "Setup"] && first.owner == "Mae" && first.source == "Inbox", "fields")
        check(first.due != nil, "leap day")
        let chinese = try CSV.ingest("类型,标题,状态,标签,覆盖人数,影响,置信度,投入\n需求,首登引导,可排期,引导；留存,800,2,60,4", into: product)
        let idea = chinese.items[2]
        check(idea.kind == .idea && idea.stage == .review && idea.rice == 240, "RICE and localized state")
        check(idea.tags == ["引导", "留存"], "localized tag separators")

        let data = "指标名称,日期,数值,单位,目标值\n增长,2024-04-03,-3.5,%,10\n增长,2024-04-01,2,%,10\n新增,2024-04-03,88,,"
        let metrics = try CSV.ingest(data, into: chinese)
        check(metrics.items.count == 5 && metrics.items[3].kind == .metric, "metric grouping")
        check(metrics.items[3].readings.map(\.value) == [2, -3.5], "sort readings")
        check(metrics.items[3].target == 10 && metrics.items[3].unit == "%", "target and unit")
        let more = try CSV.ingest("name,date,value,target\n增长,2024-04-02,1.25,12", into: metrics)
        let growth = more.items[3]
        check(growth.id == metrics.items[3].id && growth.readings.map(\.value) == [2, 1.25, -3.5], "existing metric")
        check(growth.target == 12 && growth.unit == "%", "explicit target, preserve absent unit")
        let again = try CSV.ingest(CSV.export(more), into: original)
        check(again.items.count == 5 && again.items[3].readings == growth.readings, "export and reimport")
        check(again.items[0].body == first.body && again.items[2].rice == idea.rice, "roundtrip body and score")
        var every = Product(name: "All")
        for kind in Kind.allCases {
            for state in Stage.allCases {
                every.items.append(Item(kind: kind, title: kind.rawValue + state.rawValue, stage: state))
            }
        }
        let all = try CSV.ingest(CSV.export(every), into: original)
        check(all.items.map(\.kind) == every.items.map(\.kind), "all record kinds")
        check(all.items.map(\.stage) == every.items.map(\.stage), "all stages")

        for risky in ["=1+1", "+cmd", "-cmd", "@foo", "  =sum", "\t=1", "\rtext", "＝test", "－test"] {
            let row = CSV.export(Product(name: "Test", items: [Item(kind: .note, title: risky)]))
            check(row.contains("\"'" + risky + "\""), "spreadsheet escape")
        }
        for invalid in [
            "", "title\n", "body\nx", "title,标题\nx,y", "title\nok\n\"bad", "title\n\"bad\"tail",
            "title\nbad\"quote", "title,body\nmissing", "title,body\n,empty", "title,stage\nx,wrong",
            "kind,title\ninvalid,abc", "title,due\nx,2023-02-29", "title,due\nx,2025-2-1",
            "title,kind,effort\nx,idea,0", "metric,date,value\nx,2025-01-01,NaN", "metric,value\nx,1",
            "metric,unit\n增长,kg", "metric,target\nx,10\nx,5", "metric,date\nx,2025-01-01",
        ] {
            do {
                _ = try CSV.ingest(invalid, into: metrics)
                fatalError("Expected invalid CSV: " + invalid)
            } catch {
                let detail = error.localizedDescription
                check(detail.contains("CSV row") && detail.contains("第"), "bilingual errors for " + invalid)
            }
        }
        check(metrics.items[3].target == 10 && metrics.items[3].readings.count == 2, "original product unchanged")
        print("CSV checks passed (\(count))")
    }
}
