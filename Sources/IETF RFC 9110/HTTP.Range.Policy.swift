public import Cardinal

extension IETF.RFC.`9110`.Range {

    @frozen public struct Policy: Hashable, Sendable {

        public let overlapping: Cardinal

        public let small: Cardinal

        public let unordered: Cardinal

        public let excess: Excess

        public init(overlapping: Cardinal = 2, small: Cardinal = 80, unordered: Cardinal = 2, excess: Excess = .ignore) {
            self.overlapping = overlapping
            self.small = small
            self.unordered = unordered
            self.excess = excess
        }
    }
}
