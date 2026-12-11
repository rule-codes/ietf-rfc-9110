extension IETF.RFC.`9110`.Negotiation {

    @frozen public struct LanguageRange: Sendable, Equatable, Hashable {

        public let value: String

        public init(_ value: String) throws(Error) {
            guard !value.isEmpty else { throw .empty }
            guard value != "*" else {
                self.value = value
                return
            }
            var isFirstSubtag = true
            var subtagLength = 0
            for byte in value.utf8 {
                switch byte {
                case 0x2D:
                    guard subtagLength > 0 else { throw .invalid(value) }
                    isFirstSubtag = false
                    subtagLength = 0

                case 0x41...0x5A, 0x61...0x7A:
                    guard subtagLength < 8 else { throw .invalid(value) }
                    subtagLength += 1

                case 0x30...0x39:
                    guard !isFirstSubtag, subtagLength < 8 else { throw .invalid(value) }
                    subtagLength += 1

                default:
                    throw .invalid(value)
                }
            }
            guard subtagLength > 0 else { throw .invalid(value) }
            self.value = value
        }

        public init(unchecked value: String) {
            self.value = value
        }
    }
}

extension IETF.RFC.`9110`.Negotiation.LanguageRange {

    public static let any = Self(unchecked: "*")
}

extension IETF.RFC.`9110`.Negotiation.LanguageRange: CustomStringConvertible {

    public var description: String {
        value
    }
}
