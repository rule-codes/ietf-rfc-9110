extension IETF.RFC.`9110`.Range.Spec {

    @frozen public struct Other: Hashable, Sendable {

        public let rawValue: String

        public init?(_ rawValue: String) {
            guard !rawValue.isEmpty, rawValue.utf8.allSatisfy({ (0x21...0x7E).contains($0) && $0 != 0x2C }) else {
                return nil
            }
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`9110`.Range.Spec.Other: CustomStringConvertible {
    public var description: String { rawValue }
}
