public import Cardinal

extension IETF.RFC.`9110`.Range {

    public func answer(method: IETF.RFC.`9110`.Method, length: Cardinal, policy: Policy) -> Answer {
        guard method == .get, unit == .bytes else { return .ignore }
        let unsatisfiable = Answer.unsatisfiable(Content(unsatisfied: length))
        guard specs.contains(where: { $0.isSatisfiable(length: length) }) else { return unsatisfiable }
        let positions = specs.compactMap { $0.positions(length: length) }
        guard !positions.isEmpty else { return .ignore }
        guard !Self.isExcessive(positions, policy: policy) else {
            switch policy.excess {
            case .ignore: return .ignore
            case .refuse: return unsatisfiable
            }
        }
        return .partial(positions.compactMap { Content(positions: $0, completeLength: length) })
    }

    private static func isExcessive(_ positions: [ClosedRange<Cardinal>], policy: Policy) -> Bool {
        let sorted = positions.sorted { $0.lowerBound < $1.lowerBound }
        var overlapping = Cardinal.zero
        var reach: Cardinal?
        for (index, range) in sorted.enumerated() {
            let next = sorted.dropFirst(index).dropFirst().first
            let meetsEarlier = reach.map { range.lowerBound <= $0 } ?? false
            let meetsLater = next.map { $0.lowerBound <= range.upperBound } ?? false
            if meetsEarlier || meetsLater { overlapping = overlapping.add.saturating(.one) }
            reach = reach.map { max($0, range.upperBound) } ?? range.upperBound
        }
        if overlapping > policy.overlapping { return true }

        let isAscending = zip(positions, positions.dropFirst()).allSatisfy { $0.lowerBound <= $1.lowerBound }
        guard !isAscending else { return false }
        var small = Cardinal.zero
        for range in positions where range.upperBound.subtract.saturating(range.lowerBound) < policy.small.subtract.saturating(.one) {
            small = small.add.saturating(.one)
        }
        return small > policy.unordered
    }
}
