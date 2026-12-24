extension IETF.RFC.`9110` {

    @frozen public struct MaxForwards: Hashable {

        public let remaining: UInt

        public init(_ remaining: UInt) {
            self.remaining = remaining
        }
    }
}

extension IETF.RFC.`9110`.MaxForwards {

    public init?(_ value: IETF.RFC.`9110`.Field.Value) {
        let text = value.text
        guard !text.isEmpty, text.utf8.allSatisfy({ (0x30...0x39).contains($0) }) else { return nil }
        self.init(UInt(text) ?? .max)
    }

    public func forwarded(supporting limit: UInt = .max) -> Self? {
        guard remaining > 0 else { return nil }
        return Self(min(remaining - 1, limit))
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(maxForwards: IETF.RFC.`9110`.MaxForwards) {
        self.init(unchecked: maxForwards.remaining.description)
    }
}
