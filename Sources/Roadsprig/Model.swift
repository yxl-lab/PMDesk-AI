import Foundation

enum Kind: String, Codable, CaseIterable, Identifiable {
    case feedback, research, competitor, idea, milestone, task, metric, spec, design, decision, meeting, note
    var id: Self { self }
    func name(_ zh: Bool) -> String {
        let labels: [Kind: (String, String)] = [
            .feedback: ("Feedback", "用户反馈"), .research: ("Research", "用户研究"), .competitor: ("Competitors", "竞品分析"),
            .idea: ("Backlog", "需求池"), .milestone: ("Roadmap", "路线图"), .task: ("Board", "迭代看板"),
            .metric: ("Metrics", "指标与实验"), .spec: ("Product specs", "需求文档"), .design: ("User flows", "流程与原型"),
            .decision: ("Decisions", "决策记录"), .meeting: ("Meetings", "会议与复盘"), .note: ("Notes", "知识笔记"),
        ]
        let pair = labels[self]!
        return zh ? pair.1 : pair.0
    }
    func single(_ zh: Bool) -> String {
        let labels: [Kind: (String, String)] = [
            .feedback: ("Feedback", "用户反馈"), .research: ("Research note", "研究笔记"), .competitor: ("Competitor", "竞品"),
            .idea: ("Backlog item", "需求"), .milestone: ("Milestone", "里程碑"), .task: ("Task", "任务"),
            .metric: ("Metric", "指标"), .spec: ("Product spec", "需求文档"), .design: ("User flow", "用户流程"),
            .decision: ("Decision", "决策"), .meeting: ("Meeting note", "会议记录"), .note: ("Note", "笔记"),
        ]
        return zh ? labels[self]!.1 : labels[self]!.0
    }
    var icon: String {
        switch self {
        case .feedback: return "bubble.left.and.text.bubble.right"
        case .research: return "person.2"
        case .competitor: return "scope"
        case .idea: return "tray.full"
        case .milestone: return "map"
        case .task: return "rectangle.split.3x1"
        case .metric: return "chart.xyaxis.line"
        case .spec: return "doc.text"
        case .design: return "point.3.connected.trianglepath.dotted"
        case .decision: return "arrow.triangle.branch"
        case .meeting: return "calendar"
        case .note: return "book"
        }
    }
}

enum Stage: String, Codable, CaseIterable, Identifiable {
    case todo, active, review, done
    var id: Self { self }
    func name(_ zh: Bool, _ kind: Kind = .task) -> String {
        let labels: [(String, String)]
        switch kind {
        case .feedback: labels = [("New", "待处理"), ("Investigating", "跟进中"), ("Follow up", "待回访"), ("Closed", "已解决")]
        case .idea: labels = [("Proposed", "待评估"), ("Exploring", "调研中"), ("Ready", "可排期"), ("Shipped", "已上线")]
        case .milestone: labels = [("Planned", "已规划"), ("In progress", "进行中"), ("In QA", "验收中"), ("Released", "已发布")]
        case .decision: labels = [("Proposed", "提议"), ("Discussing", "讨论中"), ("In review", "待确认"), ("Decided", "已决策")]
        case .spec, .note, .design, .research, .competitor:
            labels = [("Draft", "草稿"), ("In progress", "撰写中"), ("In review", "评审中"), ("Final", "已定稿")]
        default: labels = [("To do", "待办"), ("In progress", "进行中"), ("In review", "待验收"), ("Done", "已完成")]
        }
        let pair = labels[Self.allCases.firstIndex(of: self)!]
        return zh ? pair.1 : pair.0
    }
}

struct Reading: Codable, Hashable {
    var date: Date
    var value: Double
}
struct Revision: Codable, Hashable, Identifiable {
    var id = UUID()
    var date: Date
    var title: String
    var body: String
}
struct Item: Codable, Identifiable, Equatable {
    var id = UUID()
    var kind: Kind
    var title = ""
    var body = ""
    var stage: Stage = .todo
    var owner = ""
    var source = ""
    var tags: [String] = []
    var due: Date?
    var links: [UUID] = []
    var pinned = false
    var updated = Date()
    var reach: Double = 100
    var impact: Double = 1
    var confidence: Double = 80
    var effort: Double = 1
    var summary: String {
        let lines = body.split(whereSeparator: \.isNewline).map { String($0).trimmingCharacters(in: .whitespaces) }
        return lines.first(where: { !$0.isEmpty && !$0.hasPrefix("#") }) ?? ""
    }
    var rice: Double { effort > 0 ? reach * impact * confidence / 100 / effort : 0 }
    var target: Double = 100
    var unit = ""
    var readings: [Reading] = []
    var revisions: [Revision] = []
}

struct Product: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var vision = ""
    var items: [Item] = []
}

extension Double {
    func measurement(_ locale: Locale) -> String {
        let precision: FloatingPointFormatStyle<Double>.Configuration.Precision =
            self != 0 && abs(self) < 0.001 ? .significantDigits(1...3) : .fractionLength(0...3)
        return formatted(.number.precision(precision).locale(locale))
    }
}
