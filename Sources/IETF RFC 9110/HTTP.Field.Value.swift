extension IETF.RFC.`9110`.Field {

    public struct Value: Sendable, Hashable {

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

    /// The field value's text, as it was given, such as `https://example.com` for an `Origin` field.
    ///
    /// The text contains no CR or LF when the value came from `init(_:)`. Whitespace around it is kept: RFC 9110 section 5.5 leaves removing it to the parser of the field.
    public var text: String {
        rawValue
    }

    /// The field value's text as UTF-8 code units, for a parser of the field that reads bytes.
    public var utf8: String.UTF8View {
        text.utf8
    }
}
