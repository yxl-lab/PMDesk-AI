import Charts
import SwiftUI

struct Today: View {
    @ObservedObject var store: Store
    private var zh: Bool { store.zh }
    private var items: [Item] { store.items }
    private var queue: [Item] {
        items.filter { $0.stage != .done && ($0.pinned || [.task, .meeting, .spec].contains($0.kind)) }
            .sorted { a, b in
                if a.pinned != b.pinned { return a.pinned }
                return (a.due ?? .distantFuture) < (b.due ?? .distantFuture)
            }
    }
    private var release: Item? {
        items.filter { $0.kind == .milestone && $0.stage != .done }
            .min { ($0.due ?? .distantFuture) < ($1.due ?? .distantFuture) }
    }
    private var metric: Item? {
        let metrics = items.filter { $0.kind == .metric && !$0.readings.isEmpty }
        if let pinned = metrics.first(where: { $0.pinned }) { return pinned }
        if let id = release?.id, let match = metrics.first(where: { $0.links.contains(id) }) { return match }
        return metrics.first
    }
    private var feedback: [Item] {
        items.filter { $0.kind == .feedback && $0.stage == .todo }.sorted { $0.updated > $1.updated }
    }
    @State private var all = false
    var body: some View {
        GeometryReader { geo in
            let compact = geo.size.height < 650
            let inset: CGFloat = geo.size.width < 810 ? 23 : 30
            let gap: CGFloat = compact ? 16 : 21
            let side = max(255, (geo.size.width - 2 * inset - gap) * 0.39)
            ScrollView {
                VStack(alignment: .leading, spacing: gap) {
                    HStack(alignment: .center) {
                        Text(zh ? "今日" : "Today").font(.system(size: 28, weight: .bold)).foregroundStyle(Color.ink)
                        Spacer()
                        Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day().locale(store.locale)))
                            .foregroundStyle(Color.dim).font(.system(size: 14, weight: .medium))
                    }
                    if items.isEmpty {
                        quickStart
                    } else {
                        if let suggestion = nextStep {
                            Button {
                                store.create(suggestion.1, from: suggestion.0)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: suggestion.1.icon).font(.title2)
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text(suggestion.2).fontWeight(.semibold)
                                        Text(suggestion.0.title).foregroundStyle(Color.dim).lineLimit(1)
                                    }
                                    Spacer()
                                    Image(systemName: "arrow.right")
                                }.foregroundStyle(Color.accentInk).padding(16).background(
                                    Color.rail, in: RoundedRectangle(cornerRadius: 11))
                            }.buttonStyle(.plain)
                        }
                        HStack(spacing: gap) {
                            featured
                            trend.frame(width: side)
                        }.frame(height: compact ? 145 : 151)
                        workQueue(compact: compact)
                        feedbackSection
                        let pins = items.filter { $0.pinned && $0.stage == .done }
                        if !pins.isEmpty {
                            VStack(alignment: .leading, spacing: 0) {
                                heading(zh ? "已置顶" : "Pinned", count: pins.count)
                                ForEach(pins) { item in task(item, compact: compact) }
                            }
                        }
                    }
                }.frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, inset).padding(.top, compact ? 18 : 23).padding(.bottom, 30)
            }
        }.onChange(of: store.library.selection) { all = false }
    }

    private func workQueue(compact: Bool) -> some View {
        let tasks = queue
        let limit = max(compact ? 3 : 4, tasks.filter(\.pinned).count)
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                heading(zh ? "重点跟进" : "Up next", count: tasks.count)
                Spacer()
                if tasks.count > limit {
                    Button {
                        all.toggle()
                    } label: {
                        HStack(spacing: 6) {
                            Text(all ? (zh ? "收起" : "Show less") : (zh ? "查看全部" : "View all"))
                            Image(systemName: all ? "chevron.up" : "arrow.right").font(.caption.weight(.semibold))
                        }
                    }.buttonStyle(.plain).foregroundStyle(Color.accentInk)
                }
            }.frame(height: 25).padding(.bottom, 6)
            if tasks.isEmpty {
                smallAction(zh ? "添加待办" : "Add a task", .task)
            } else {
                let rows = tasks.prefix(all ? tasks.count : limit)
                ForEach(rows) { row in
                    task(row, compact: compact)
                    if rows.last?.id != row.id { Color.hairline.frame(height: 1) }
                }
            }
        }
    }

    private var feedbackSection: some View {
        let requests = feedback
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 18) {
                heading(zh ? "新反馈" : "New feedback", count: requests.count)
                Spacer()
                Button {
                    store.create(.feedback)
                } label: {
                    Label(zh ? "记录反馈" : "Capture feedback", systemImage: "plus")
                }
                Button {
                    store.go(.feedback)
                } label: {
                    HStack(spacing: 6) {
                        Text(zh ? "查看全部" : "View all")
                        Image(systemName: "arrow.right").font(.caption.weight(.semibold))
                    }
                }
            }.frame(height: 25).buttonStyle(.plain).foregroundStyle(Color.accentInk)
            if requests.isEmpty {
                Text(zh ? "所有反馈都已跟进。" : "You're caught up on feedback.")
                    .foregroundStyle(Color.dim)
            } else {
                HStack(spacing: 13) {
                    ForEach(requests.prefix(3)) { item in
                        Button {
                            store.open(id: item.id)
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(item.title).font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(Color.ink).lineLimit(2)
                                    .multilineTextAlignment(.leading)
                                Spacer(minLength: 0)
                                HStack(spacing: 5) {
                                    Text(item.source.isEmpty ? item.kind.name(zh) : item.source).lineLimit(1)
                                    Spacer(minLength: 0)
                                    Text(shortDate(item.updated)).fixedSize()
                                }.font(.system(size: 12)).foregroundStyle(Color.dim)
                            }.padding(14).frame(
                                maxWidth: .infinity, minHeight: 96, maxHeight: 96, alignment: .topLeading
                            )
                            .contentShape(Rectangle())
                        }.buttonStyle(HoverButton()).card(11).help(item.title)
                    }
                }
            }
        }
    }

    private var nextStep: (Item, Kind, String)? {
        guard !items.contains(where: { $0.kind == .milestone }) else { return nil }
        if let spec = items.last(where: { $0.kind == .spec && $0.stage != .done }) {
            return (spec, .milestone, zh ? "为这份需求文档规划首次发布" : "Plan the first release for this spec")
        }
        if let idea = items.last(where: { $0.kind == .idea && $0.stage != .done }) {
            return (idea, .spec, zh ? "从这条需求起草产品文档" : "Draft a spec from this backlog item")
        }
        if let quote = feedback.first {
            return (quote, .idea, zh ? "将这条反馈提为需求，保留原话和来源" : "Create a backlog item linked to this request")
        }
        return nil
    }
    func shortDate(_ date: Date) -> String {
        let cal = Calendar.current
        if cal.isDateInToday(date) { return zh ? "今天" : "Today" }
        if cal.isDateInTomorrow(date) { return zh ? "明天" : "Tomorrow" }
        if cal.isDateInYesterday(date) { return zh ? "昨天" : "Yesterday" }
        return date.formatted(.dateTime.month(.abbreviated).day().locale(store.locale))
    }
    private func heading(_ label: String, count: Int) -> some View {
        HStack(spacing: 9) {
            Text(label).font(.system(size: 17, weight: .semibold)).foregroundStyle(Color.ink)
            Text(String(count)).font(.system(size: 12, weight: .medium)).foregroundStyle(Color.dim)
                .monospacedDigit().padding(.horizontal, 6).padding(.vertical, 2)
                .background(Color.rail, in: RoundedRectangle(cornerRadius: 5))
        }
    }
    private func task(_ item: Item, compact: Bool) -> some View {
        let past = (item.due ?? .distantFuture) < Calendar.current.startOfDay(for: .now) && item.stage != .done
        return HStack(spacing: 10) {
            if item.kind == .task {
                Button {
                    var done = item
                    done.stage = item.stage == .done ? .todo : .done
                    if store.save(done) { store.notify(zh ? "已更新任务" : "Task updated") }
                } label: {
                    Image(systemName: item.stage == .done ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 16)).foregroundStyle(Color.accentInk)
                        .frame(width: 20, height: 32).contentShape(Rectangle())
                }.buttonStyle(.plain)
                    .accessibilityLabel((zh ? "切换完成状态，" : "Toggle completion for ") + item.title)
                    .help(zh ? "切换完成状态" : "Toggle completion")
            } else {
                Image(systemName: item.kind.icon).frame(width: 20).foregroundStyle(Color.accentInk)
            }
            Button {
                store.open(id: item.id)
            } label: {
                HStack(spacing: 10) {
                    Text(item.title).font(.system(size: 14, weight: .medium)).foregroundStyle(Color.ink).lineLimit(1)
                    if item.pinned {
                        Image(systemName: "pin.fill").font(.system(size: 10)).foregroundStyle(Color.dim)
                    }
                    Spacer(minLength: 8)
                    if !item.owner.isEmpty {
                        Text(item.owner).foregroundStyle(Color.dim).font(.callout).lineLimit(1)
                            .frame(maxWidth: 100, alignment: .trailing)
                    }
                    HStack(spacing: 4) {
                        if let due = item.due {
                            if past { Image(systemName: "exclamationmark.circle") }
                            Text(shortDate(due))
                        }
                    }.font(.system(size: 13)).foregroundStyle(past ? Color.amber : Color.dim)
                        .frame(width: zh ? 72 : 92, alignment: .trailing)
                }.padding(.trailing, 5).frame(height: compact ? 41 : 47).contentShape(Rectangle())
            }.buttonStyle(HoverButton()).help(item.title + " · " + item.stage.name(zh, item.kind))
        }
    }
    @ViewBuilder private var featured: some View {
        if let release {
            let tasks = items.filter { $0.kind == .task && $0.links.contains(release.id) }
            let completed = tasks.filter { $0.stage == .done }.count
            let progress = Double(completed) / Double(max(1, tasks.count))
            Button {
                store.panel = .trace(release.id)
            } label: {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Text(zh ? "下一次发布" : "Next release").foregroundStyle(Color.dim)
                        Spacer()
                        Text(zh ? "发布简报" : "Release brief")
                        Image(systemName: "arrow.up.right").font(.caption.weight(.semibold))
                    }.foregroundStyle(Color.accentInk).font(.system(size: 13, weight: .medium))
                    Spacer(minLength: 0)
                    HStack(alignment: .firstTextBaseline) {
                        Text(release.title).font(.system(size: 21, weight: .semibold)).lineLimit(1)
                        Spacer()
                        if !tasks.isEmpty {
                            Text(progress.formatted(.percent.precision(.fractionLength(0)).locale(store.locale)))
                                .font(.system(size: 19, weight: .bold)).monospacedDigit().fixedSize()
                        }
                    }.foregroundStyle(Color.ink)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.dim.opacity(0.16))
                            Capsule().fill(Color.tone(0x3158f5, 0x91b1ff)).frame(width: geo.size.width * progress)
                        }
                    }.frame(height: 6).padding(.vertical, 3)
                    Spacer(minLength: 0)
                    HStack {
                        if tasks.isEmpty {
                            Text(zh ? "尚未关联任务" : "No tasks linked")
                        } else {
                            Text(
                                zh
                                    ? "已完成 \(completed) / \(tasks.count) 项任务"
                                    : "\(completed) of \(tasks.count) \(tasks.count == 1 ? "task" : "tasks") done")
                        }
                        Spacer()
                        if let due = release.due { Text(shortDate(due)) }
                    }.font(.system(size: 13)).foregroundStyle(Color.dim)
                }
                .padding(.horizontal, 20).padding(.vertical, 17).frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.tone(0xeff4ff, 0x252b3a), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.tone(0xd8e0f4, 0x3a4254)))
            }.buttonStyle(.plain).help(release.title)
        } else {
            smallAction(zh ? "规划下一次发布" : "Plan your next release", .milestone)
                .frame(maxHeight: .infinity).card()
        }
    }
    @ViewBuilder private var trend: some View {
        if let metric, let last = metric.readings.last {
            Button {
                store.open(id: metric.id)
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    Text(metric.title).lineLimit(1).font(.system(size: 13, weight: .medium)).foregroundStyle(Color.dim)
                    HStack(alignment: .firstTextBaseline) {
                        Text(last.value.measurement(store.locale) + metric.unit)
                            .font(.system(size: 28, weight: .bold)).lineLimit(1)
                            .minimumScaleFactor(0.7).foregroundStyle(Color.ink)
                        Spacer()
                        Text((zh ? "目标 " : "Goal ") + metric.target.measurement(store.locale) + metric.unit)
                            .font(.system(size: 13)).foregroundStyle(Color.dim).lineLimit(1)
                    }
                    if metric.readings.count == 1 {
                        Label((zh ? "首次记录 · " : "Baseline · ") + shortDate(last.date), systemImage: "flag")
                            .foregroundStyle(Color.accentInk).frame(
                                maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    } else {
                        sparkline(Array(metric.readings.suffix(20)))
                    }
                }.padding(.horizontal, 20).padding(.vertical, 17).frame(maxHeight: .infinity).card(12)
            }.buttonStyle(.plain).help(metric.title)
        } else {
            smallAction(zh ? "定义关键指标" : "Define a metric", .metric).frame(maxHeight: .infinity).card()
        }
    }
    private func sparkline(_ points: [Reading]) -> some View {
        let values = points.map(\.value)
        let low = values.min() ?? 0
        let high = values.max() ?? 0
        let range = low < high ? high - low : max(abs(high) * 0.1, 1)
        let floor = low - range * 0.24
        let tint = Color.tone(0x3158f5, 0x91b1ff)
        return Chart(Array(points.enumerated()), id: \.offset) { index, reading in
            AreaMark(x: .value("Sample", index), yStart: .value("Base", floor), yEnd: .value("Value", reading.value))
                .foregroundStyle(
                    LinearGradient(
                        colors: [tint.opacity(0.20), tint.opacity(0.02)],
                        startPoint: .top, endPoint: .bottom))
            LineMark(x: .value("Sample", index), y: .value("Value", reading.value))
                .foregroundStyle(tint).lineStyle(StrokeStyle(lineWidth: 2.5, lineJoin: .round))
            if index == points.count - 1 {
                PointMark(x: .value("Sample", index), y: .value("Value", reading.value)).foregroundStyle(tint)
            }
        }.chartXAxis(.hidden).chartYAxis(.hidden).chartYScale(domain: floor...(high + range * 0.24))
            .accessibilityLabel(zh ? "最近的指标读数" : "Recent measurements")
    }
    func smallAction(_ label: String, _ kind: Kind) -> some View {
        Button {
            store.create(kind)
        } label: {
            Label(label, systemImage: "plus.circle").foregroundStyle(Color.accentInk).frame(maxWidth: .infinity).padding()
        }.buttonStyle(HoverButton())
    }
    var quickStart: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(zh ? "从一个真实问题开始" : "Start with a customer problem").font(.title2.bold())
            Text(
                zh
                    ? "记录用户原话，关联需求，再从需求创建产品文档。按 ⌘ K 可以随时找回它们。"
                    : "Capture a quote, link it to a backlog item, then draft a spec from that item. Find any of them with ⌘ K."
            ).foregroundStyle(Color.dim)
            ForEach([Kind.feedback, .idea, .spec, .task]) { kind in
                Button {
                    store.create(kind)
                } label: {
                    HStack {
                        Image(systemName: kind.icon).foregroundStyle(Color.accentInk).frame(width: 24)
                        Text((zh ? "新建" : "New ") + kind.single(zh))
                        Spacer()
                        Image(systemName: "arrow.right").foregroundStyle(Color.dim)
                    }.padding(16).card(9)
                }.buttonStyle(.plain)
            }
        }.padding(24).background(Color.mist, in: RoundedRectangle(cornerRadius: 16))
    }
}
