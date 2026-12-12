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
        return metrics.first { $0.pinned } ?? metrics.first { $0.links.contains(release?.id ?? UUID()) }
            ?? metrics.first
    }
    private var feedback: [Item] {
        items.filter { $0.kind == .feedback && $0.stage == .todo }.sorted { $0.updated > $1.updated }
    }
    @State private var all = false
    var body: some View {
        GeometryReader { geo in
            let side = max(270, (geo.size.width - 76) * 0.37)
            ScrollView {
                VStack(alignment: .leading, spacing: 21) {
                    HStack(alignment: .center) {
                        Text(zh ? "今日" : "Today").font(.system(size: 28, weight: .bold)).foregroundStyle(Color.ink)
                        Spacer()
                        Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day().locale(store.locale)))
                            .foregroundStyle(Color.dim).fontWeight(.medium)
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
                                }.foregroundStyle(Color.leaf).padding(16).background(
                                    Color.mist, in: RoundedRectangle(cornerRadius: 11))
                            }.buttonStyle(.plain)
                        }
                        HStack(alignment: .top, spacing: 18) {
                            VStack(alignment: .leading, spacing: 22) {
                                featured
                                HStack {
                                    heading(zh ? "重点跟进" : "Up next", count: queue.count)
                                    Spacer()
                                    if queue.count > 6 {
                                        Button(all ? (zh ? "收起" : "Show less") : (zh ? "查看全部" : "View all")) {
                                            all.toggle()
                                        }
                                        .buttonStyle(.plain).foregroundStyle(Color.leaf)
                                    }
                                }
                                .padding(.bottom, -12)
                                if queue.isEmpty {
                                    smallAction(zh ? "添加待办" : "Add a task", .task)
                                } else {
                                    VStack(spacing: 0) {
                                        ForEach(queue.prefix(all ? queue.count : max(6, queue.filter(\.pinned).count)))
                                        { row in
                                            task(row)
                                            Divider()
                                        }
                                    }
                                }
                                let pins = items.filter { $0.pinned && !queue.contains($0) }
                                if !pins.isEmpty {
                                    heading(zh ? "已置顶" : "Pinned", count: pins.count)
                                    ForEach(pins) { item in task(item) }
                                }
                            }.frame(maxWidth: .infinity)
                            VStack(alignment: .leading, spacing: 22) {
                                trend
                                HStack {
                                    heading(zh ? "新反馈" : "New feedback", count: feedback.count)
                                    Spacer()
                                    Button {
                                        store.go(.feedback)
                                    } label: {
                                        Image(systemName: "arrow.up.right")
                                    }
                                    .help(zh ? "所有反馈" : "All feedback").buttonStyle(.plain).foregroundStyle(Color.dim)
                                }.padding(.bottom, -8)
                                if feedback.isEmpty {
                                    smallAction(zh ? "记录用户反馈" : "Capture feedback", .feedback)
                                } else {
                                    VStack(spacing: 0) {
                                        ForEach(feedback.prefix(4)) { item in
                                            if feedback.first?.id != item.id { Divider().padding(.horizontal, 14) }
                                            Button {
                                                store.open(id: item.id)
                                            } label: {
                                                VStack(alignment: .leading, spacing: 6) {
                                                    Text(item.title).font(.system(size: 13, weight: .medium))
                                                        .foregroundStyle(Color.ink)
                                                        .lineLimit(2).multilineTextAlignment(.leading)
                                                    HStack {
                                                        Text(item.source.isEmpty ? item.kind.name(zh) : item.source)
                                                            .lineLimit(1)
                                                        Spacer()
                                                        Text(shortDate(item.updated))
                                                    }.font(.system(size: 11.5)).foregroundStyle(Color.dim)
                                                }.padding(15).frame(maxWidth: .infinity, alignment: .leading)
                                            }.buttonStyle(HoverButton())
                                        }
                                    }.card()
                                }
                                Button {
                                    store.create(.feedback)
                                } label: {
                                    Label(zh ? "记录反馈" : "Capture feedback", systemImage: "plus").foregroundStyle(
                                        Color.leaf)
                                }.buttonStyle(.plain)
                            }.frame(width: side)
                        }
                    }
                }.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 28).padding(.top, 24).padding(
                    .bottom, 36)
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
    func heading(_ label: String, count: Int) -> some View {
        HStack(spacing: 8) {
            Text(label).font(.system(size: 16, weight: .semibold)).foregroundStyle(Color.ink)
            Text(String(count)).font(.system(size: 12, weight: .medium)).foregroundStyle(Color.dim)
                .padding(.horizontal, 6).padding(.vertical, 2).background(
                    Color.rail, in: RoundedRectangle(cornerRadius: 5))
        }
    }
    func task(_ item: Item) -> some View {
        let past = (item.due ?? .distantFuture) < Calendar.current.startOfDay(for: .now) && item.stage != .done
        return HStack(spacing: 11) {
            if item.kind == .task {
                Button {
                    var done = item
                    done.stage = item.stage == .done ? .todo : .done
                    if store.save(done) { store.notify(zh ? "已更新任务" : "Task updated") }
                } label: {
                    Image(
                        systemName: item.stage == .done
                            ? "checkmark.circle.fill"
                            : item.stage == .active
                                ? "circle.lefthalf.filled" : item.stage == .review ? "circle.dotted.circle" : "circle"
                    )
                    .font(.system(size: 16)).foregroundStyle(
                        item.stage == .todo ? Color.dim : item.stage == .review ? .violet : .leaf
                    )
                    .frame(width: 18, height: 32)
                }.buttonStyle(.plain).help(zh ? "切换完成状态" : "Toggle completion")
            } else {
                Image(systemName: item.kind.icon).frame(width: 18).foregroundStyle(Color.violet)
            }
            Button {
                store.open(id: item.id)
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.title).font(.system(size: 13.5, weight: .medium)).foregroundStyle(Color.ink)
                            .lineLimit(1)
                        HStack(spacing: 5) {
                            if item.pinned {
                                Image(systemName: "pin.fill").font(.system(size: 9)).foregroundStyle(Color.leaf)
                            }
                            Text([item.kind.single(zh), item.owner].filter { !$0.isEmpty }.joined(separator: "  ·  "))
                                .lineLimit(1)
                        }.foregroundStyle(Color.dim).font(.system(size: 11.5))
                    }
                    Spacer()
                    if let due = item.due {
                        HStack(spacing: 4) {
                            if past { Image(systemName: "exclamationmark.circle") }
                            Text(shortDate(due))
                        }.font(.system(size: 12, weight: .medium)).foregroundStyle(past ? Color.amber : Color.dim)
                            .fixedSize()
                    }
                }.padding(.trailing, 5).frame(height: 58)
            }.buttonStyle(HoverButton())
        }
    }
    @ViewBuilder var featured: some View {
        if let release {
            let tasks = items.filter { $0.kind == .task && $0.links.contains(release.id) }
            let completed = tasks.filter { $0.stage == .done }.count
            let progress = Double(completed) / Double(max(1, tasks.count))
            Button {
                store.panel = .trace(release.id)
            } label: {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label(zh ? "下一次发布" : "Next release", systemImage: "flag.fill").fontWeight(.medium)
                        Spacer()
                        Text(zh ? "发布简报" : "Release brief")
                        Image(systemName: "arrow.up.right")
                    }.foregroundStyle(Color.leaf).font(.system(size: 12))
                    HStack(alignment: .firstTextBaseline) {
                        Text(release.title).font(.system(size: 21, weight: .semibold)).lineLimit(1)
                        Spacer()
                        if !tasks.isEmpty {
                            Text(progress.formatted(.percent.precision(.fractionLength(0)).locale(store.locale))).font(
                                .system(size: 19, weight: .semibold, design: .rounded))
                        }
                    }.foregroundStyle(Color.ink)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.sprig.opacity(0.14))
                            Capsule().fill(Color.sprig).frame(width: geo.size.width * progress)
                        }
                    }.frame(height: 7).padding(.vertical, 3)
                    HStack {
                        Text(zh ? "已完成 \(completed) / \(tasks.count) 项任务" : "\(completed) of \(tasks.count) tasks done")
                        Spacer()
                        if let due = release.due { Label(shortDate(due), systemImage: "calendar") }
                    }.font(.system(size: 12)).foregroundStyle(Color.dim)
                }.padding(20).frame(height: 154)
                    .background(
                        LinearGradient(
                            colors: [Color.tone(0xe6f5ee, 0x19352f), Color.tone(0xf2f7ec, 0x26372f)],
                            startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 14)
                    )
                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Color.sprig.opacity(0.14)))
            }.buttonStyle(.plain)
        } else {
            smallAction(zh ? "规划下一次发布" : "Plan your next release", .milestone).frame(height: 154).card()
        }
    }
    @ViewBuilder var trend: some View {
        if let metric, let last = metric.readings.last {
            Button {
                store.open(id: metric.id)
            } label: {
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Text(metric.title).lineLimit(1).fontWeight(.medium)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                    }.font(.system(size: 12)).foregroundStyle(Color.dim)
                    HStack(alignment: .firstTextBaseline) {
                        Text(last.value.measurement(store.locale) + metric.unit)
                            .font(.system(size: 24, weight: .semibold, design: .rounded)).lineLimit(1)
                            .minimumScaleFactor(0.7).foregroundStyle(Color.ink)
                        Spacer()
                        Text((zh ? "目标 " : "Goal ") + metric.target.measurement(store.locale) + metric.unit)
                            .font(.caption).foregroundStyle(Color.dim).lineLimit(1)
                    }
                    if metric.readings.count == 1 {
                        Label((zh ? "首次记录 · " : "Baseline · ") + shortDate(last.date), systemImage: "flag")
                            .foregroundStyle(Color.leaf).frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                    } else {
                        Chart(Array(metric.readings.suffix(20).enumerated()), id: \.offset) { i, reading in
                            AreaMark(x: .value("Date", i), y: .value("Value", reading.value))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.sprig.opacity(0.24), Color.sprig.opacity(0)], startPoint: .top,
                                        endPoint: .bottom)
                                )
                                .interpolationMethod(.monotone)
                            LineMark(x: .value("Date", i), y: .value("Value", reading.value))
                                .foregroundStyle(Color.sprig).lineStyle(StrokeStyle(lineWidth: 2)).interpolationMethod(
                                    .monotone)
                            if reading == last {
                                PointMark(x: .value("Date", i), y: .value("Value", reading.value)).foregroundStyle(
                                    Color.sprig)
                            }
                        }.chartXAxis(.hidden).chartYAxis(.hidden).chartYScale(domain: .automatic(includesZero: false))
                            .frame(height: 50)
                    }
                }.padding(18).frame(height: 154).card(14)
            }.buttonStyle(.plain)
        } else {
            smallAction(zh ? "定义关键指标" : "Define a metric", .metric).frame(height: 154).card()
        }
    }
    func smallAction(_ label: String, _ kind: Kind) -> some View {
        Button {
            store.create(kind)
        } label: {
            Label(label, systemImage: "plus.circle").foregroundStyle(Color.leaf).frame(maxWidth: .infinity).padding()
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
                        Image(systemName: kind.icon).foregroundStyle(Color.leaf).frame(width: 24)
                        Text((zh ? "新建" : "New ") + kind.single(zh))
                        Spacer()
                        Image(systemName: "arrow.right").foregroundStyle(Color.dim)
                    }.padding(16).card(9)
                }.buttonStyle(.plain)
            }
        }.padding(24).background(Color.mist, in: RoundedRectangle(cornerRadius: 16))
    }
}
