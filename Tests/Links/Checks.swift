import Foundation

@main struct LinkChecks {
    static func main() {
        for zh in [true, false] {
            let items = Sample.product(zh: zh).items
            let graph = LinkPath(items)
            let trail = graph.shortest(from: graph.start, to: graph.end)
            precondition(trail.map(\.kind) == [.feedback, .idea, .milestone, .metric])
            precondition(graph.shortest(from: graph.end, to: graph.start).count == 4)
            precondition(graph.shortest(from: graph.start, to: graph.start).count == 1)
            let isolated = items.first { $0.kind == .metric && $0.links.isEmpty }!
            precondition(graph.shortest(from: graph.start, to: isolated.id).isEmpty)
            precondition(graph.shortest(from: UUID(), to: graph.end).isEmpty)
            precondition(graph.shortest(from: graph.start, to: nil).isEmpty)
            let paired = LinkPath([isolated, items[0]])
            precondition(paired.start != paired.end && paired.shortest(from: paired.start, to: paired.end).isEmpty)
        }
        var a = Item(kind: .feedback)
        var b = Item(kind: .idea)
        var c = Item(kind: .spec)
        var d = Item(kind: .metric)
        a.links = [a.id, b.id, UUID(), c.id, b.id]
        b.links = [a.id, d.id, c.id]
        c.links = [a.id, d.id, b.id]
        d.links = [b.id, c.id]
        let g = LinkPath([d, c, b, a])
        precondition(g.shortest(from: a.id, to: d.id) == [a, b, d])
        precondition(g.shortest(from: c.id, to: b.id) == [c, b])
        precondition(LinkPath([]).end == nil && LinkPath([a]).end == nil)
        var chain = (0..<2000).map { _ in Item(kind: .note) }
        for i in 0..<(chain.count - 1) {
            let (u, v) = (chain[i].id, chain[i + 1].id)
            chain[i].links.append(v)
            chain[i + 1].links.append(u)
        }
        precondition(LinkPath(chain).shortest(from: chain[0].id, to: chain.last!.id).count == chain.count)
        print(
            "Trace links passed · samples, equal paths, cycles, orphaned IDs, disconnected components and 2,000 records"
        )
    }
}
