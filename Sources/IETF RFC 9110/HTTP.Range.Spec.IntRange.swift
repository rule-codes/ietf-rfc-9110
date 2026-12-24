public import Cardinal

extension IETF.RFC.`9110`.Range.Spec {

    @frozen public struct IntRange: Hashable, Sendable {

        public let first: Cardinal

        public let last: Cardinal?

        public init?(first: Cardinal, last: Cardinal? = nil) {
            if let last, last < first { return nil }
            self.first = first
            self.last = last
        }
    }
}
