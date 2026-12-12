import Charts
import SwiftUI

@MainActor
struct PlanningView: View {
    @ObservedObject var store: Store
    let kind: Kind
    let items: [Item]

    @State private var ranking: Rank = .rice
    @State private var ascending = false
    @State private var filter: Stage?
    @State private var showFormula = false
    @State private var sprint: String?
    @State private var dropLane: Stage?
    @State private var hoverID: UUID?

    private var zh: Bool { store.zh }
    private var index: [UUID: Item] { Dictionary(uniqueKeysWithValues: store.items.map { ($0.id, $0) }) }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                let width = max(0, geo.size.width - 56)
                VStack(alignment: .leading, spacing: 16) {
                    switch kind {
                    case .idea: backlog(width: width)
                    case .milestone: roadmap
                    case .task: board(height: max(320, geo.size.height - 94))
                    case .metric:
                        let count = max(1, min(items.count, Int((width + 16) / 356)))
                        let card = GridItem(.flexible(), spacing: 16, alignment: .top)
                        LazyVGrid(columns: Array(repeating: card, count: count), spacing: 16) {
                            ForEach(items) { item in
                                OutcomeCard(store: store, item: item)
                            }
                        }
                    default: EmptyView()
                    }
                }
                .frame(width: width, alignment: .topLeading)
                .padding(.horizontal, 28)
                .padding(.top, 16)
                .padding(.bottom, 28)
            }
        }
    }

    private func number(_ value: Double) -> String {
        let precision: FloatingPointFormatStyle<Double>.Configuration.Precision =
            value > 0 && value < 0.01 ? .significantDigits(1...3) : .fractionLength(0...2)
        return value.formatted(.number.precision(precision).locale(store.locale))
    }

    private func overdue(_ item: Item) -> Bool {
        guard let date = item.due, item.stage != .done else { return false }
        return date < Calendar.current.startOfDay(for: Date())
    }

    private func dueLabel(_ item: Item, full: Bool = false) -> some View {
        Group {
            if let date = item.due {
                let style = Date.FormatStyle.dateTime.month(.abbreviated).day().locale(store.locale)
                let late = overdue(item)
                let name = date.formatted(
                    full || !Calendar.current.isDate(date, equalTo: Date(), toGranularity: .year) ? style.year() : style
                )
                Label(name, systemImage: late ? "exclamationmark.triangle" : "calendar")
                    .font(.system(size: 11, weight: late ? .medium : .regular))
                    .foregroundStyle(late ? Color.amber : Color.dim)
                    .help(late ? (zh ? "已逾期" : "Overdue") : name)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
    }

    private func stageColor(_ stage: Stage) -> Color {
        switch stage {
        case .todo: return .secondary
        case .active: return .accentInk
        case .review: return .violet
        case .done: return .dim
        }
    }

    private func stageIcon(_ stage: Stage) -> String {
        switch stage {
        case .todo: return "circle.dashed"
        case .active: return "circle.lefthalf.filled"
        case .review: return "circle.dotted.circle"
        case .done: return "checkmark.circle.fill"
        }
    }

    private func stageLabel(_ stage: Stage) -> some View {
        HStack(spacing: 5) {
            Image(systemName: stageIcon(stage)).foregroundStyle(stageColor(stage))
            Text(stage.name(zh, kind)).lineLimit(1)
        }
        .font(.system(size: 12, weight: .medium))
    }

    @discardableResult
    private func move(_ id: UUID, to stage: Stage) -> Bool {
        guard var current = store.items.first(where: { $0.id == id && $0.kind == kind }) else { return false }
        if current.stage == stage { return true }
        current.stage = stage
        return store.save(current)
    }

    @ViewBuilder private func itemActions(_ item: Item) -> some View {
        Button(zh ? "打开" : "Open") { store.open(id: item.id) }
        if item.kind == .milestone {
            Button(zh ? "查看发布简报" : "View release brief") { store.panel = .trace(item.id) }
            Button(zh ? "添加关联任务" : "Add linked task") { store.create(.task, from: item) }
        } else if item.kind == .idea {
            Button(zh ? "起草需求文档" : "Draft product spec") { store.create(.spec, from: item) }
            Button(zh ? "记录取舍理由" : "Log a decision") { store.create(.decision, from: item) }
        }
        Divider()
        Section(zh ? "更改状态" : "Move to") {
            ForEach(Stage.allCases) { stage in
                Button {
                    move(item.id, to: stage)
                } label: {
                    Label(stage.name(zh, item.kind), systemImage: stage == item.stage ? "checkmark" : stageIcon(stage))
                }
                .disabled(stage == item.stage)
            }
        }
    }

    private func actions(_ item: Item) -> some View {
        Menu {
            itemActions(item)
        } label: {
            Image(systemName: "ellipsis").frame(width: 19, height: 20)
                .foregroundStyle(.secondary)
        }
        .menuIndicator(.hidden)
        .menuStyle(.borderlessButton)
        .fixedSize()
        .accessibilityLabel(zh ? "更多操作，\(item.title)" : "Actions for \(item.title)")
    }

    // MARK: Prioritization

    private enum Rank: Int, CaseIterable {
        case reach, impact, confidence, effort, rice

        func value(_ item: Item) -> Double {
            switch self {
            case .reach: return item.reach
            case .impact: return item.impact
            case .confidence: return item.confidence
            case .effort: return item.effort
            case .rice: return item.rice
            }
        }

        func name(_ zh: Bool) -> String {
            let names =
                zh ? ["覆盖人数", "影响程度", "置信度", "投入人月", "RICE"] : ["Reach", "Impact", "Confidence", "Effort", "RICE"]
            return names[rawValue]
        }

        func width(_ width: CGFloat) -> CGFloat {
            let extra = min(32, max(0, (width - 700) * 0.1))
            return (self == .confidence ? 91 : self == .rice ? 78 : 70) + extra
        }
    }

    private var ranked: [Item] {
        items.filter { filter == nil || filter == $0.stage }.sorted { a, b in
            let x = ranking.value(a)
            let y = ranking.value(b)
            if x == y { return a.title.localizedStandardCompare(b.title) == .orderedAscending }
            return ascending ? x < y : x > y
        }
    }

    @ViewBuilder private func backlog(width: CGFloat) -> some View {
        HStack {
            Picker(zh ? "状态" : "Status", selection: $filter) {
                Text(zh ? "全部" : "All").tag(nil as Stage?)
                ForEach(Stage.allCases) { stage in
                    Text(stage.name(zh, .idea)).tag(Optional(stage))
                }
            }
            .labelsHidden().pickerStyle(.segmented).fixedSize()
            Spacer()
            Button {
                showFormula.toggle()
            } label: {
                Label(zh ? "评分规则" : "How RICE works", systemImage: "questionmark.circle")
                    .font(.callout).foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .popover(isPresented: $showFormula) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(zh ? "如何评估需求优先级" : "Compare backlog items").font(.headline)
                    Text(zh ? "覆盖人数 × 影响程度 × 置信度 ÷ 投入人月" : "Reach × Impact × Confidence ÷ Effort")
                        .font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.accentInk)
                    Text(
                        zh
                            ? "以一个季度为周期，估算能触达多少人、对单个用户的帮助有多大，再按证据的可信程度折算。投入按整支团队的总人月计算。"
                            : "Estimate how many people you’ll reach in a quarter and how much each person benefits. Weight that by your confidence in the evidence, then divide by total team effort in person-months."
                    )
                    Text(
                        zh
                            ? "例如，覆盖 500 人、影响为 2、置信度为 80%、投入 4 人月，得分 200。"
                            : "For example, 500 people × 2 × 80% ÷ 4 person-months gives a score of 200."
                    )
                    .foregroundStyle(.secondary)
                }
                .lineSpacing(2).frame(width: 323).fixedSize(horizontal: false, vertical: true).padding(20)
            }
        }
        let entries = ranked
        let records = index
        LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
            Section {
                ForEach(Array(entries.enumerated()), id: \.element.id) { offset, item in
                    backlogRow(item, offset + 1, width, records)
                    Divider()
                }
                if entries.isEmpty {
                    Button(zh ? "该状态下没有需求，查看全部" : "No items in this stage. Show all") {
                        filter = nil
                    }.buttonStyle(.link).padding(.vertical, 40)
                }
            } header: {
                HStack(spacing: 0) {
                    Text("#").frame(width: 28, alignment: .leading)
                    Text(Kind.idea.single(zh)).frame(maxWidth: .infinity, alignment: .leading)
                    if width >= 800 {
                        Text(zh ? "状态" : "Status").frame(width: 98, alignment: .leading)
                    }
                    ForEach(Rank.allCases, id: \.rawValue) { key in
                        Button {
                            if ranking == key {
                                ascending.toggle()
                            } else {
                                ranking = key
                                ascending = key == .effort
                            }
                        } label: {
                            HStack(spacing: 3) {
                                if ranking == key {
                                    Image(systemName: ascending ? "arrow.up" : "arrow.down").font(
                                        .system(size: 10, weight: .bold))
                                }
                                Text(key.name(zh))
                            }
                            .foregroundStyle(ranking == key ? Color.primary : Color.secondary)
                            .frame(width: key.width(width), alignment: .trailing).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .help(zh ? "按\(key.name(zh))排序" : "Sort by \(key.name(false).lowercased())")
                    }
                    Color.clear.frame(width: 32, height: 1)
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary).padding(.horizontal, 12).frame(height: 36)
                .background(Color.mist, in: RoundedRectangle(cornerRadius: 8))
                .background(Color.paper)
            }
        }
    }

    private func backlogRow(_ item: Item, _ rank: Int, _ width: CGFloat, _ records: [UUID: Item]) -> some View {
        let evidence = item.links.filter { records[$0]?.kind == .feedback || records[$0]?.kind == .research }.count
        return HStack(spacing: 0) {
            Button {
                store.open(id: item.id)
            } label: {
                HStack(spacing: 0) {
                    Text("\(rank)").font(.callout).foregroundStyle(.secondary).frame(width: 28, alignment: .leading)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(item.title).font(.system(size: 14, weight: .medium)).lineLimit(2)
                            .multilineTextAlignment(.leading)
                        HStack(spacing: 9) {
                            if width < 800 { stageLabel(item.stage) }
                            if evidence > 0 {
                                Label("\(evidence)", systemImage: "quote.bubble")
                                    .help(zh ? "关联反馈和研究" : "Linked feedback and research")
                            }
                            if !item.owner.isEmpty { Text(item.owner).lineLimit(1) }
                        }
                        .font(.system(size: 11)).foregroundStyle(.secondary)
                    }
                    .padding(.trailing, 8).frame(maxWidth: .infinity, alignment: .leading)
                    if width >= 800 { stageLabel(item.stage).frame(width: 98, alignment: .leading) }
                    ForEach(Rank.allCases, id: \.rawValue) { key in
                        let score = key == .rice
                        Text(number(key.value(item)) + (key == .confidence ? "%" : ""))
                            .font(.system(size: score ? 14 : 13, weight: score ? .semibold : .regular))
                            .foregroundStyle(score ? Color.accentInk : Color.primary)
                            .lineLimit(1).minimumScaleFactor(0.8)
                            .padding(.leading, 6).frame(width: key.width(width), alignment: .trailing)
                    }
                }
                .padding(.vertical, 14).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            actions(item).frame(width: 32, alignment: .trailing)
        }
        .monospacedDigit().padding(.horizontal, 12)
        .background(hoverID == item.id ? Color.mist : Color.clear, in: RoundedRectangle(cornerRadius: 8))
        .onHover { hovering in updateHover(item.id, hovering) }
        .contextMenu { itemActions(item) }
    }

    private func updateHover(_ id: UUID, _ hovering: Bool) {
        if hovering { hoverID = id } else if hoverID == id { hoverID = nil }
    }

    // MARK: Release horizons

    private enum Horizon: Int, CaseIterable {
        case now, next, later, released

        init(_ item: Item, today: Date) {
            if item.stage == .done {
                self = .released
                return
            }
            let days = item.due.flatMap { Calendar.current.dateComponents([.day], from: today, to: $0).day } ?? .max
            if item.stage != .todo || days <= 30 {
                self = .now
            } else if days <= 90 {
                self = .next
            } else {
                self = .later
            }
        }

        func name(_ zh: Bool) -> String {
            (zh ? ["当前", "接下来", "远期", "已发布"] : ["Now", "Next", "Later", "Released"])[rawValue]
        }

        func detail(_ zh: Bool) -> String {
            (zh
                ? ["进行中或 30 天内到期", "第 31 至 90 天", "90 天后或待定", ""]
                : ["Underway or due in the next 30 days", "31–90 days out", "Beyond 90 days or unscheduled", ""])[
                    rawValue]
        }
    }

    private var roadmap: some View {
        let records = index
        let today = Calendar.current.startOfDay(for: Date())
        let groups = Dictionary(grouping: items) { Horizon($0, today: today) }
        return LazyVStack(alignment: .leading, spacing: 12) {
            ForEach(Horizon.allCases, id: \.rawValue) { horizon in
                if let releases = groups[horizon] {
                    HStack(spacing: 10) {
                        Circle().fill(horizon == .now ? Color.brandBlue : Color.secondary.opacity(0.55)).frame(
                            width: 8, height: 8)
                        Text(horizon.name(zh)).font(.system(size: 15, weight: .semibold))
                        Text(horizon.detail(zh)).font(.callout).foregroundStyle(.secondary)
                        Rectangle().fill(Color.hairline).frame(height: 1)
                    }
                    .padding(.top, 6)
                    ForEach(
                        releases.sorted {
                            if horizon == .released { return ($0.due ?? $0.updated) > ($1.due ?? $1.updated) }
                            return ($0.due ?? .distantFuture) < ($1.due ?? .distantFuture)
                        }
                    ) { item in
                        release(item, related: item.links.compactMap { records[$0] })
                    }
                }
            }
        }
    }

    private func release(_ item: Item, related: [Item]) -> some View {
        let tasks = related.filter { $0.kind == .task }
        let done = tasks.filter { $0.stage == .done }.count
        return HStack(spacing: 16) {
            Rectangle().fill(Color.hairline).frame(width: 1).padding(.leading, 3.5)
            VStack(alignment: .leading, spacing: 13) {
                HStack {
                    Button {
                        store.open(id: item.id)
                    } label: {
                        Text(item.title).font(.system(size: 16, weight: .semibold)).lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }.buttonStyle(.plain)
                    if let version = item.tags.first {
                        Text(version).font(.system(size: 11, weight: .medium))
                            .lineLimit(1).foregroundStyle(Color.accentInk)
                            .padding(.horizontal, 7).padding(.vertical, 3)
                            .background(Color.brandBlue.opacity(0.1), in: RoundedRectangle(cornerRadius: 5))
                    }
                    Spacer()
                    Button {
                        store.panel = .trace(item.id)
                    } label: {
                        Label(zh ? "发布简报" : "Brief", systemImage: "point.3.connected.trianglepath.dotted")
                            .foregroundStyle(Color.accentInk)
                    }.buttonStyle(.plain)
                    stageLabel(item.stage)
                    actions(item)
                }
                if !item.summary.isEmpty {
                    Text(item.summary).font(.callout).foregroundStyle(.secondary).lineLimit(2)
                }
                HStack(spacing: 14) {
                    dueLabel(item, full: true)
                    if !item.owner.isEmpty {
                        Label(item.owner, systemImage: "person").font(.callout).lineLimit(1).foregroundStyle(.secondary)
                    }
                    Spacer()
                    if tasks.isEmpty {
                        Button {
                            store.create(.task, from: item)
                        } label: {
                            Label(zh ? "添加关联任务" : "Add linked task", systemImage: "plus")
                        }.buttonStyle(.link).font(.callout)
                    } else {
                        ProgressView(value: Double(done), total: Double(tasks.count))
                            .tint(Color.brandBlue).frame(width: 114)
                            .accessibilityLabel(zh ? "任务进度" : "Task progress")
                        Text(zh ? "已完成 \(done)/\(tasks.count) 项任务" : "\(done) of \(tasks.count) complete")
                            .font(.callout).monospacedDigit().foregroundStyle(.secondary).fixedSize()
                    }
                }
                if !related.isEmpty {
                    Divider()
                    DisclosureGroup {
                        VStack(spacing: 9) {
                            ForEach(related) { linked in
                                Button {
                                    store.open(id: linked.id)
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: linked.kind.icon).foregroundStyle(.secondary).frame(width: 16)
                                        Text(linked.title).lineLimit(1)
                                        Spacer()
                                        Text(linked.stage.name(zh, linked.kind)).foregroundStyle(.secondary)
                                        Image(systemName: "arrow.up.right").font(.caption).foregroundStyle(.secondary)
                                    }
                                    .contentShape(Rectangle())
                                }.buttonStyle(.plain).font(.callout)
                            }
                        }.padding(.top, 8)
                    } label: {
                        Text(zh ? "关联内容（\(related.count)）" : "Linked work (\(related.count))")
                            .font(.callout).foregroundStyle(.secondary)
                    }
                }
            }
            .padding(17)
            .background(Color.paper, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hairline))
            .contextMenu { itemActions(item) }
        }
    }

    // MARK: Delivery

    // A restored product can retain all of the original item IDs. Bind each
    // drag to its product so a drop cannot modify another copy of that item.
    func dragToken(_ task: Item) -> String {
        "pmdesk-task-\(store.current?.id.uuidString ?? "")-\(task.id.uuidString)"
    }

    func dropTasks(_ tokens: [String], into stage: Stage) -> Bool {
        guard kind == .task, tokens.count == 1, let token = tokens.first,
            let task = items.first(where: { $0.kind == .task && dragToken($0) == token })
        else { return false }
        return move(task.id, to: stage)
    }

    @ViewBuilder private func board(height: CGFloat) -> some View {
        let tags = Set(store.items.filter { $0.kind == .task }.flatMap(\.tags))
            .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
        let tag = sprint.flatMap { tags.contains($0) ? $0 : nil }
        let tasks = tag.map { name in items.filter { $0.tags.contains(name) } } ?? items
        let groups = Dictionary(grouping: tasks, by: \.stage)
        let done = groups[.done]?.count ?? 0
        HStack(spacing: 12) {
            if !tags.isEmpty {
                Picker(zh ? "迭代或标签" : "Sprint or tag", selection: $sprint) {
                    Text(zh ? "所有迭代" : "All sprints").tag(nil as String?)
                    ForEach(tags, id: \.self) { Text($0).tag(Optional($0)) }
                }
                .labelsHidden().pickerStyle(.menu).frame(maxWidth: 186)
                .onChange(of: tags, initial: true) { _, newTags in
                    if let sprint, !newTags.contains(sprint) { self.sprint = nil }
                }
            }
            Spacer()
            Text(zh ? "已完成 \(done)/\(tasks.count)" : "\(done) of \(tasks.count) done")
                .font(.callout).monospacedDigit().foregroundStyle(.secondary)
            ProgressView(value: Double(done), total: Double(max(1, tasks.count)))
                .tint(Color.brandBlue).frame(width: 108)
                .accessibilityLabel(zh ? "迭代进度" : "Sprint progress")
        }
        HStack(alignment: .top, spacing: 10) {
            ForEach(Stage.allCases) { stage in
                lane(stage, tasks: groups[stage] ?? [], height: height, sprint: tag)
            }
        }
    }

    private func lane(_ stage: Stage, tasks: [Item], height: CGFloat, sprint: String?) -> some View {
        let targeted = dropLane == stage
        return VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 5) {
                stageLabel(stage)
                Text("\(tasks.count)").foregroundStyle(.secondary).font(.callout).monospacedDigit()
                Spacer(minLength: 0)
                Button {
                    store.create(.task, stage: stage, tags: sprint.map { [$0] } ?? [])
                } label: {
                    Image(systemName: "plus").font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary).frame(width: 21, height: 23).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(zh ? "在“\(stage.name(true))”中创建任务" : "Add a task to \(stage.name(false))")
            }
            .padding(.horizontal, 4)
            ForEach(tasks) { item in
                taskCard(item)
                    .draggable(dragToken(item))
                    .contextMenu { itemActions(item) }
            }
            if tasks.isEmpty {
                Text(zh ? "将任务拖到这里" : "Drop a task here")
                    .font(.callout).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 75)
                    .overlay(
                        RoundedRectangle(cornerRadius: 9).stroke(Color.hairline, style: StrokeStyle(dash: [4, 3])))
            }
        }
        .padding(9)
        .frame(maxWidth: .infinity, minHeight: height, maxHeight: .infinity, alignment: .topLeading)
        .background(targeted ? Color.brandBlue.opacity(0.12) : Color.mist, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(targeted ? Color.brandBlue : Color.clear))
        .contentShape(Rectangle())
        .dropDestination(for: String.self) { values, _ in
            dropTasks(values, into: stage)
        } isTargeted: { active in
            if active { dropLane = stage } else if dropLane == stage { dropLane = nil }
        }
    }

    private func taskCard(_ item: Item) -> some View {
        Button {
            store.open(id: item.id)
        } label: {
            taskContent(item).padding(11).frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(Color.paper, in: RoundedRectangle(cornerRadius: 9))
        .overlay(
            RoundedRectangle(cornerRadius: 9).stroke(hoverID == item.id ? Color.accentInk.opacity(0.5) : Color.hairline)
        )
        .overlay(alignment: .topTrailing) { actions(item).padding(10) }
        .shadow(color: .black.opacity(0.03), radius: 2, y: 1)
        .onHover { hovering in updateHover(item.id, hovering) }
    }

    private func taskContent(_ item: Item) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(item.title).font(.system(size: 13, weight: .medium)).lineSpacing(2)
                .lineLimit(4).multilineTextAlignment(.leading)
                .padding(.trailing, 23)
                .frame(maxWidth: .infinity, minHeight: 20, alignment: .topLeading)
            if let tag = sprint.flatMap({ item.tags.contains($0) ? $0 : nil }) ?? item.tags.first {
                Text(tag).font(.system(size: 11, weight: .medium))
                    .lineLimit(1).foregroundStyle(Color.accentInk)
                    .padding(.horizontal, 7).padding(.vertical, 3)
                    .background(Color.brandBlue.opacity(0.1), in: RoundedRectangle(cornerRadius: 5))
            }
            if !item.owner.isEmpty || item.due != nil {
                HStack(spacing: 4) {
                    if !item.owner.isEmpty {
                        Text(String(item.owner.prefix(1)).uppercased())
                            .font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary)
                            .frame(width: 20, height: 20).background(Color.mist, in: Circle())
                            .help(item.owner)
                        ViewThatFits(in: .horizontal) {
                            Text(item.owner).font(.system(size: 11)).lineLimit(1).foregroundStyle(.secondary)
                            Color.clear.frame(width: 0, height: 1)
                        }
                    }
                    Spacer(minLength: 0)
                    dueLabel(item)
                }
            }
        }
    }
}

// The chart tracks a target, not an assumption that larger readings are always better.
@MainActor
private struct OutcomeCard: View {
    @ObservedObject var store: Store
    let item: Item

    @State private var hovered: Reading?
    @State private var recording = false
    @State private var date = Date()
    @State private var value = ""

    private var zh: Bool { store.zh }

    private func formatted(_ value: Double, delta: Bool = false) -> String {
        let prefix = (delta && value > 0) ? "+" : ""
        let isRate = ["%", "％"].contains(item.unit)
        let number = value.measurement(store.locale)
        let suffix =
            isRate && delta ? (zh ? " 个百分点" : " pp") : (item.unit.isEmpty || isRate ? item.unit : " " + item.unit)
        return prefix + number + suffix
    }

    var body: some View {
        let history = item.readings.sorted { $0.date < $1.date }
        let selection = hovered.flatMap { history.lastIndex(of: $0) } ?? history.indices.last
        let selected = selection.map { history[$0] }
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Button {
                    store.open(id: item.id)
                } label: {
                    Text(item.title).font(.system(size: 15, weight: .semibold)).lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                }
                .buttonStyle(.plain).help(item.title)
                Button {
                    date = Date()
                    value = ""
                    recording = true
                } label: {
                    Image(systemName: "plus.circle").font(.system(size: 16))
                        .foregroundStyle(Color.accentInk)
                }
                .buttonStyle(.plain)
                .help(zh ? "记录数据" : "Log reading")
                .accessibilityLabel(zh ? "记录数据" : "Log reading")
                .popover(isPresented: $recording) { entryForm }
            }
            if !item.summary.isEmpty {
                Text(item.summary)
                    .font(.callout).foregroundStyle(Color.dim).lineLimit(2, reservesSpace: true)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(selected.map { formatted($0.value) } ?? "—")
                    .font(.system(size: 27, weight: .semibold, design: .rounded))
                    .minimumScaleFactor(0.6).lineLimit(1)
                Spacer(minLength: 4)
                if let selected {
                    Text(selected.date.formatted(.dateTime.year().month(.abbreviated).day().locale(store.locale)))
                        .font(.callout).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            if history.isEmpty {
                Button(zh ? "记录第一笔数据" : "Log the first reading") {
                    date = Date()
                    value = ""
                    recording = true
                }
                .buttonStyle(.link)
                .frame(maxWidth: .infinity, minHeight: 132)
                .background(Color.mist, in: RoundedRectangle(cornerRadius: 8))
            } else {
                trend(history).frame(height: 132)
            }
            HStack(spacing: 5) {
                Image(systemName: "target").foregroundStyle(.secondary)
                Text(zh ? "目标 \(formatted(item.target))" : "Target \(formatted(item.target))")
                    .lineLimit(1)
                Spacer()
                if let selection, selection > 0 {
                    let difference = history[selection].value - history[selection - 1].value
                    Text(
                        zh
                            ? "较上次 \(formatted(difference, delta: true))"
                            : "\(formatted(difference, delta: true)) vs. previous"
                    )
                    .lineLimit(1).foregroundStyle(.secondary)
                }
            }
            .font(.callout)
            Divider()
            HStack(spacing: 8) {
                Button {
                    store.open(id: item.id)
                } label: {
                    HStack(spacing: 7) {
                        Text(
                            zh ? "\(history.count) 条记录" : history.count == 1 ? "1 reading" : "\(history.count) readings"
                        )
                        .fixedSize()
                        if !item.source.isEmpty {
                            Text("·")
                            Text(item.source).lineLimit(1)
                        }
                        Spacer(minLength: 0)
                    }
                    .foregroundStyle(Color.dim).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Menu {
                    Button(zh ? "记录实验结论" : "Log a decision") { store.create(.decision, from: item) }
                    Button(zh ? "安排复盘" : "Plan a review") { store.create(.meeting, from: item) }
                    if !item.links.isEmpty {
                        Section(zh ? "关联内容" : "Linked work") {
                            ForEach(store.items.filter { item.links.contains($0.id) }) { related in
                                Button {
                                    store.open(id: related.id)
                                } label: {
                                    Label(related.title, systemImage: related.kind.icon)
                                }
                            }
                        }
                    }
                } label: {
                    Text(zh ? "复盘与决策" : "Review").foregroundStyle(Color.accentInk)
                }
                .menuStyle(.borderlessButton).fixedSize()
            }
            .font(.callout)
        }
        .monospacedDigit().padding(18)
        .background(Color.paper, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hairline))
        .onChange(of: item.readings) { _, _ in hovered = nil }
    }

    private func trend(_ entries: [Reading]) -> some View {
        let start = entries[0].date
        let end = entries[entries.count - 1].date
        let domain = start == end ? start.addingTimeInterval(-43200)...end.addingTimeInterval(43200) : start...end
        let interval = end.timeIntervalSince(start)
        let labels = interval < 86400 * 3 ? [start, end] : [start, start.addingTimeInterval(interval / 2), end]
        let stamp = Date.FormatStyle.dateTime.month(.abbreviated).day().locale(store.locale)
        let format =
            Calendar.current.isDate(start, inSameDayAs: end) && start != end
            ? Date.FormatStyle.dateTime.hour().minute().locale(store.locale)
            : Calendar.current.isDate(start, equalTo: end, toGranularity: .year) ? stamp : stamp.year(.twoDigits)
        let low = min(entries.map(\.value).min() ?? item.target, item.target)
        let high = max(entries.map(\.value).max() ?? item.target, item.target)
        let pad = low == high ? max(1, abs(low) * 0.08) : (high - low) * 0.14
        let dateTitle = zh ? "日期" : "Date"
        return Chart {
            RuleMark(y: .value(zh ? "目标" : "Target", item.target))
                .foregroundStyle(Color.secondary.opacity(0.72))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 4]))
            ForEach(entries.indices, id: \.self) { i in
                let point = entries[i]
                LineMark(x: .value(dateTitle, point.date), y: .value(item.title, point.value))
                    .foregroundStyle(Color.accentInk).lineStyle(StrokeStyle(lineWidth: 2))
                if entries.count <= 16 || i == entries.count - 1 {
                    PointMark(x: .value(dateTitle, point.date), y: .value(item.title, point.value))
                        .foregroundStyle(Color.accentInk).symbolSize(i == entries.count - 1 ? 42 : 19)
                }
            }
            if let hovered {
                RuleMark(x: .value(dateTitle, hovered.date)).foregroundStyle(Color.secondary.opacity(0.4))
                PointMark(x: .value(dateTitle, hovered.date), y: .value(item.title, hovered.value))
                    .foregroundStyle(Color.accentInk).symbolSize(62)
            }
        }
        .chartXScale(domain: domain, range: .plotDimension(padding: 5))
        .chartYScale(domain: (low - pad)...(high + pad))
        .chartXAxis {
            AxisMarks(values: start == end ? [start] : labels) { axis in
                if let date = axis.as(Date.self) {
                    let anchor: UnitPoint =
                        start == end ? .top : date == start ? .topLeading : date == end ? .topTrailing : .top
                    AxisValueLabel(anchor: anchor) {
                        Text(date.formatted(format)).fixedSize()
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { _ in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                AxisValueLabel()
            }
        }
        .chartOverlay { proxy in
            GeometryReader { geometry in
                Color.clear.contentShape(Rectangle())
                    .onContinuousHover { phase in
                        guard case .active(let location) = phase, let plot = proxy.plotFrame,
                            geometry[plot].contains(location),
                            let day = proxy.value(atX: location.x - geometry[plot].minX, as: Date.self)
                        else {
                            hovered = nil
                            return
                        }
                        hovered = entries.min {
                            abs($0.date.timeIntervalSince(day)) < abs($1.date.timeIntervalSince(day))
                        }
                    }
            }
        }
        .environment(\.locale, store.locale)
    }

    private var parsedValue: Double? {
        EditorFigures(item, locale: store.locale).number(value)
    }

    private var entryForm: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(zh ? "记录数据" : "Log reading").font(.headline)
            Text(item.title).lineLimit(2).foregroundStyle(.secondary)
            DatePicker(zh ? "日期" : "Date", selection: $date, displayedComponents: [.date])
                .environment(\.locale, store.locale)
            HStack {
                TextField(zh ? "数值" : "Value", text: $value)
                if !item.unit.isEmpty { Text(item.unit).foregroundStyle(.secondary).lineLimit(1) }
            }
            if !value.isEmpty && parsedValue == nil {
                Text(zh ? "请输入有效数字。" : "Enter a valid number.").font(.callout).foregroundStyle(Color.amber)
            }
            HStack {
                Spacer()
                Button(zh ? "取消" : "Cancel") { recording = false }.keyboardShortcut(.cancelAction)
                Button(zh ? "记录" : "Save reading") {
                    guard let parsedValue, var metric = store.items.first(where: { $0.id == item.id }) else { return }
                    metric.readings.append(Reading(date: date, value: parsedValue))
                    if store.save(metric) { recording = false }
                }
                .keyboardShortcut(.defaultAction).disabled(parsedValue == nil)
            }
        }.frame(width: 275).padding(18)
    }
}
