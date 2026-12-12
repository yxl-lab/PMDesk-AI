import Foundation

/// An immutable snapshot of one product. A link means "related", never "caused".
struct LinkPath {
    let records: [UUID: Item]
    let start: UUID?
    let end: UUID?

    init(_ items: [Item]) {
        let index = Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
        records = index
        let source =
            items.first { $0.kind == .feedback && !$0.links.isEmpty }
            ?? items.first { !$0.links.isEmpty } ?? items.first
        start = source?.id
        let reachable = Self.search(from: source?.id, in: index).queue.dropFirst()
        end =
            reachable.first { index[$0]?.kind == .metric } ?? reachable.first { index[$0]?.kind == .milestone }
            ?? reachable.last ?? items.first { $0.id != source?.id }?.id
    }

    // Breadth first. Discovery order follows the saved link order, even when several paths tie.
    private static func search(from start: UUID?, in records: [UUID: Item], until destination: UUID? = nil)
        -> (queue: [UUID], previous: [UUID: UUID])
    {
        guard let start, records[start] != nil else { return ([], [:]) }
        var queue = [start]
        var previous: [UUID: UUID] = [:]
        var cursor = 0
        while cursor < queue.count {
            let id = queue[cursor]
            cursor += 1
            if id == destination { break }
            for next in records[id]?.links ?? [] where next != start && previous[next] == nil && records[next] != nil {
                previous[next] = id
                queue.append(next)
            }
        }
        return (queue, previous)
    }

    func shortest(from origin: UUID?, to destination: UUID?) -> [Item] {
        guard let origin, var id = destination, records[origin] != nil, records[id] != nil else { return [] }
        let parents = Self.search(from: origin, in: records, until: id).previous
        var result = [id]
        while id != origin {
            guard let parent = parents[id] else { return [] }
            result.append(parent)
            id = parent
        }
        return result.reversed().compactMap { records[$0] }
    }
}
