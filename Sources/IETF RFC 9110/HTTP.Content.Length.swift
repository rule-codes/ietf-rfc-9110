public import Cardinal

extension IETF.RFC.`9110`.Content {

    @frozen public struct Length: Hashable {

        public let count: Cardinal

        public init(_ count: Cardinal) {
            self.count = count
        }
    }
}

extension IETF.RFC.`9110`.Content.Length {

    public init?(_ values: [IETF.RFC.`9110`.Field.Value]) throws(Error) {
        guard !values.isEmpty else { return nil }
        var tokens: [String] = []
        for value in values {
            for element in value.text.utf8.split(separator: UInt8(ascii: ","), omittingEmptySubsequences: false) {
                let token = element.drop(while: Self.isBlank).reversed().drop(while: Self.isBlank).reversed()
                guard !token.isEmpty, token.allSatisfy({ (0x30...0x39).contains($0) }) else {
                    throw .invalid(value.text)
                }
                tokens.append(String(decoding: token, as: UTF8.self))
            }
        }
        let numerals = Set(tokens.map { String($0.drop(while: { $0 == "0" })) })
        guard let first = tokens.first, numerals.count == 1, let numeral = numerals.first else { throw .conflicting(tokens) }
        guard let count = numeral.isEmpty ? .zero : Cardinal(numeral) else { throw .excessive(first) }
        self.init(count)
    }

    public init?(_ headers: IETF.RFC.`9110`.Message.Headers) throws(Error) {
        try self.init(headers[.contentLength])
    }

    private static func isBlank(_ byte: UInt8) -> Bool {
        byte == 0x20 || byte == 0x09
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(contentLength: IETF.RFC.`9110`.Content.Length) {
        self.init(unchecked: contentLength.count.description)
    }
}
