extension IETF.RFC.`9110`.Field {

    @frozen public struct Value: Hashable {

        public let rawValue: String

        public init(_ rawValue: String) throws(Error) {

            if rawValue.utf8.contains(0x0D) {
                throw Error.invalidFieldValue(
                    value: rawValue,
                    reason:
                        "Header field value contains CR (carriage return) character, forbidden by RFC 9110 §5.5"
                )
            }

            if rawValue.utf8.contains(0x0A) {
                throw Error.invalidFieldValue(
                    value: rawValue,
                    reason:
                        "Header field value contains LF (line feed) character, forbidden by RFC 9110 §5.5"
                )
            }

            if rawValue.utf8.contains(0x00) {
                throw Error.invalidFieldValue(
                    value: rawValue,
                    reason: "Header field value contains NUL character, forbidden by RFC 9110 §5.5"
                )
            }

            self.rawValue = rawValue
        }

        public init(unchecked rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`9110`.Field.Value: CustomStringConvertible {
    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public var text: String {
        rawValue
    }

    public var utf8: String.UTF8View {
        text.utf8
    }
}
