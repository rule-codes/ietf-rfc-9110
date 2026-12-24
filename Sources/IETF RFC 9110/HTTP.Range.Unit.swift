extension IETF.RFC.`9110`.Range {

    @frozen public struct Unit: Sendable {

        public let rawValue: String

        public init?(_ rawValue: String) {
            guard !rawValue.isEmpty, rawValue.utf8.allSatisfy(IETF.RFC.`9110`.Token.isTchar) else { return nil }
            self.rawValue = rawValue
        }

        private init(unchecked rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`9110`.Range.Unit: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.description.lowercased() == rhs.description.lowercased()
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(rawValue.lowercased())
    }
}

extension IETF.RFC.`9110`.Range.Unit {

    public static var bytes: Self { Self(unchecked: "bytes") }

    public static var none: Self { Self(unchecked: "none") }
}

extension IETF.RFC.`9110`.Range.Unit: CustomStringConvertible {
    public var description: String { rawValue }
}
