import Foundation

enum CSV {
    private struct Invalid: LocalizedError {
        let row: Int
        let reason: String

        init(_ row: Int, _ reason: String) {
            self.row = row
            self.reason = reason
        }

        var errorDescription: String? { "CSV row \(row) / 第 \(row) 行 · " + reason }
    }

    private enum Column: String, CaseIterable {
        case kind, title, body, source, tags, stage, owner, due
        case reach, impact, confidence, effort
        case date, value, unit, target
        case metric

        static func named(_ text: String) -> Self? {
            let key = text.lowercased().filter { !$0.isWhitespace && $0 != "_" && $0 != "-" }
            let aliases: [String: Self] = [
                "类型": .kind, "类别": .kind, "type": .kind, "标题": .title, "名称": .title, "name": .title,
                "正文": .body, "内容": .body, "描述": .body, "description": .body, "来源": .source, "渠道": .source,
                "标签": .tags, "状态": .stage, "阶段": .stage, "status": .stage, "负责人": .owner,
                "截止日期": .due, "到期日": .due, "截止时间": .due, "duedate": .due,
                "覆盖人数": .reach, "覆盖": .reach, "影响": .impact, "影响力": .impact,
                "置信度": .confidence, "投入": .effort, "工作量": .effort,
                "指标": .metric, "指标名称": .metric, "metricname": .metric, "日期": .date,
                "值": .value, "读数": .value, "数值": .value, "指标值": .value, "单位": .unit,
                "目标": .target, "目标值": .target,
            ]
            return aliases[key] ?? Self(rawValue: key)
        }
    }

    private static let kinds: [String: Kind] = {
        var result: [String: Kind] = ["反馈": .feedback, "prd": .spec, "文档": .spec]
        for kind in Kind.allCases {
            for name in [kind.rawValue, kind.single(true), kind.single(false), kind.name(true), kind.name(false)] {
                result[name.lowercased()] = kind
            }
        }
        return result
    }()

    private static func calendarDayFormatter() -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.isLenient = false
        return formatter
    }

    /// A quoted newline belongs to its field. Numbers in diagnostics refer to logical CSV rows.
    private static func parse(_ text: String) throws -> [[String]] {
        enum State { case start, plain, quoted, closing }
        var state = State.start
        var field = ""
        var row: [String] = []
        var rows: [[String]] = []

        func finishField() {
            row.append(field)
            field = ""
            state = .start
        }
        func finishRow() {
            if state == .start && row.isEmpty { return }
            finishField()
            rows.append(row)
            row = []
        }

        for ch in text.dropFirst(text.first == "\u{feff}" ? 1 : 0) {
            if state == .quoted {
                if ch == "\"" { state = .closing } else { field.append(ch) }
            } else if ch == "," {
                finishField()
            } else if ch == "\n" || ch == "\r" || ch == "\r\n" {
                finishRow()
            } else if ch == "\"" && state != .plain {
                if state == .closing { field.append(ch) }
                state = .quoted
            } else if state == .closing || ch == "\"" {
                throw Invalid(rows.count + 1, "Unexpected text or quote / 引号位置不正确")
            } else {
                state = .plain
                field.append(ch)
            }
        }
        guard state != .quoted else { throw Invalid(rows.count + 1, "Unclosed quote / 引号未闭合") }
        finishRow()
        return rows
    }

    /// Validate against a value copy. A failure never leaves a partially imported product.
    static func ingest(_ text: String, into product: Product) throws -> Product {
        let rows = try parse(text)
        guard let header = rows.first, rows.count > 1 else {
            throw Invalid(1, "Expected headers and data / 请提供表头和数据")
        }
        var columns: [Column: Int] = [:]
        for (index, label) in header.enumerated() {
            guard let column = Column.named(label) else { continue }
            guard columns[column] == nil else {
                throw Invalid(1, "Duplicate column / 表头重复 · " + column.rawValue)
            }
            columns[column] = index
        }
        guard columns[.title] != nil || columns[.metric] != nil else {
            throw Invalid(1, "Missing title or metric / 缺少标题或指标名称")
        }

        let formatter = calendarDayFormatter()
        var result = product
        var metrics: [String: [Int]] = [:]
        for (index, item) in product.items.enumerated() where item.kind == .metric {
            metrics[item.title, default: []].append(index)
        }
        var importedTargets: [Int: Double] = [:]
        var changed = Set<Int>()
        for (offset, row) in rows.dropFirst().enumerated() {
            let n = offset + 2
            guard row.count == header.count else {
                throw Invalid(n, "Wrong number of fields / 列数与表头不一致")
            }
            func field(_ column: Column) -> String {
                columns[column].map { row[$0].trimmingCharacters(in: .whitespacesAndNewlines) } ?? ""
            }
            func date(_ column: Column) throws -> Date? {
                let raw = field(column)
                if raw.isEmpty { return nil }
                guard let date = formatter.date(from: raw), formatter.string(from: date) == raw else {
                    throw Invalid(n, "\(column.rawValue) must be YYYY-MM-DD / 日期格式应为年-月-日")
                }
                return date
            }
            func number(_ column: Column) throws -> Double? {
                let raw = field(column)
                if raw.isEmpty { return nil }
                guard let value = Double(raw), value.isFinite else {
                    throw Invalid(n, "Invalid number / 数值无效 · " + column.rawValue)
                }
                return value
            }

            let metric = field(.metric)
            let title = metric.isEmpty ? field(.title) : metric
            guard !title.isEmpty else { throw Invalid(n, "Missing title / 标题不能为空") }
            let measurement = !metric.isEmpty || !field(.value).isEmpty || !field(.date).isEmpty
            let type = field(.kind).lowercased()
            let kind: Kind
            if type.isEmpty {
                kind = measurement ? .metric : .feedback
            } else if let mapped = kinds[type] {
                kind = mapped
            } else {
                throw Invalid(n, "Unknown kind / 无法识别的类型")
            }

            var item = Item(kind: kind, title: title)
            if let body = columns[.body] { item.body = row[body] }
            item.source = field(.source)
            item.owner = field(.owner)
            item.due = try date(.due)
            item.tags = field(.tags).split { ",;|，；、".contains($0) }
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
            let stage = field(.stage).lowercased()
            if !stage.isEmpty {
                guard
                    let value = Stage.allCases.first(where: {
                        [$0.rawValue, $0.name(true, kind), $0.name(false, kind).lowercased()].contains(stage)
                    })
                else { throw Invalid(n, "Unknown stage for this kind / 状态与类型不符") }
                item.stage = value
            }
            if kind == .idea {
                item.reach = try number(.reach) ?? item.reach
                item.impact = try number(.impact) ?? item.impact
                item.confidence = try number(.confidence) ?? item.confidence
                item.effort = try number(.effort) ?? item.effort
                guard item.reach >= 0, item.impact >= 0, (0...100).contains(item.confidence),
                    item.effort > 0, item.rice.isFinite
                else {
                    throw Invalid(n, "Check RICE inputs / 请检查 RICE 评分参数")
                }
            }
            if kind != .metric {
                guard !measurement else { throw Invalid(n, "Expected metric kind / 数据列仅适用于指标") }
                result.items.append(item)
                continue
            }

            let matches = metrics[title] ?? []
            guard matches.count < 2 else {
                throw Invalid(n, "Multiple metrics with this title / 同名指标不唯一")
            }
            let index = matches.first ?? result.items.count
            if matches.isEmpty {
                result.items.append(item)
                metrics[title] = [index]
            }
            if let target = try number(.target) {
                if let previous = importedTargets[index], previous != target {
                    throw Invalid(n, "Conflicting targets / 同一指标的目标值不一致")
                }
                importedTargets[index] = target
                result.items[index].target = target
            }
            let unit = field(.unit)
            if !unit.isEmpty {
                let previous = result.items[index].unit
                guard previous.isEmpty || previous == unit else {
                    throw Invalid(n, "Conflicting units / 同一指标的单位不一致")
                }
                result.items[index].unit = unit
            }
            let day = try date(.date)
            let value = try number(.value)
            if let day, let value {
                result.items[index].readings.append(Reading(date: day, value: value))
            } else if day != nil || value != nil {
                throw Invalid(n, "Provide date and value together / 请同时填写日期和数值")
            }
            changed.insert(index)
        }
        for index in changed {
            result.items[index].readings.sort { $0.date < $1.date }
            result.items[index].updated = Date()
        }
        return result
    }

    /// Quote all cells. A spreadsheet may evaluate formulas even inside quoted text.
    private static func quote(_ input: String) -> String {
        let first = input.trimmingCharacters(in: .whitespacesAndNewlines.union(.controlCharacters)).first
        let formula = first.map { "=+-@＝＋－＠".contains($0) } ?? false
        let control = input.utf8.first.map { [9, 10, 13].contains($0) } ?? false
        let protected = control || (formula && Double(input)?.isFinite != true) ? "'" + input : input
        return "\"" + protected.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    static func export(_ product: Product) -> String {
        let formatter = calendarDayFormatter()
        var csv = "\u{feff}" + Column.allCases.filter { $0 != .metric }.map(\.rawValue).joined(separator: ",") + "\r\n"
        for item in product.items {
            var fields = [
                item.kind.rawValue, item.title, item.body, item.source, item.tags.joined(separator: ";"),
                item.stage.rawValue, item.owner, item.due.map(formatter.string(from:)) ?? "",
            ]
            fields +=
                item.kind == .idea
                ? [String(item.reach), String(item.impact), String(item.confidence), String(item.effort)]
                : ["", "", "", ""]
            let readings: [Reading?] = item.readings.isEmpty ? [nil] : item.readings.map { $0 }
            for reading in readings {
                let values = [
                    reading.map { formatter.string(from: $0.date) } ?? "", reading.map { String($0.value) } ?? "",
                    item.unit, item.kind == .metric ? String(item.target) : "",
                ]
                csv += (fields + values).map(quote).joined(separator: ",") + "\r\n"
            }
        }
        return csv
    }
}
