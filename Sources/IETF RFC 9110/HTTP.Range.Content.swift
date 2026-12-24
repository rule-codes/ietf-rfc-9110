public import Cardinal

extension IETF.RFC.`9110`.Range {

    @frozen public struct Content: Hashable, Sendable {

        public let unit: Unit

        public let positions: ClosedRange<Cardinal>?

        public let completeLength: Cardinal?

        public init?(unit: Unit = .bytes, positions: ClosedRange<Cardinal>, completeLength: Cardinal?) {
            if let completeLength, completeLength <= positions.upperBound { return nil }
            self.unit = unit
            self.positions = positions
            self.completeLength = completeLength
        }

        public init(unit: Unit = .bytes, unsatisfied completeLength: Cardinal) {
            self.unit = unit
            self.positions = nil
            self.completeLength = completeLength
        }
    }
}
