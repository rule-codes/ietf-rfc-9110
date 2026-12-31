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
        try self.init(walking: values)
    }

    public init?(_ headers: IETF.RFC.`9110`.Message.Headers) throws(Error) {
        try self.init(walking: headers.each(.contentLength))
    }

    private init?(walking values: some Swift.Sequence<IETF.RFC.`9110`.Field.Value>) throws(Error) {
        var first: Substring.UTF8View?
        var isConflicting = false
        for value in values {
            let text = value.text
            var rest = text.utf8[...]
            while true {
                let end = rest.firstIndex(of: UInt8(ascii: ",")) ?? rest.endIndex
                let token = Self.trimmed(rest[..<end])
                guard !token.isEmpty, token.allSatisfy({ (0x30...0x39).contains($0) }) else { throw .invalid(text) }
                if let first {
                    if !Self.numeral(first).elementsEqual(Self.numeral(token)) { isConflicting = true }
                } else {
                    first = token
                }
                guard end < rest.endIndex else { break }
                rest = rest[rest.index(after: end)...]
            }
        }
        guard let first else { return nil }
        guard !isConflicting else { throw .conflicting(Self.tokens(values)) }
        var count: UInt = 0
        for digit in first {
            let (shifted, isLarge) = count.multipliedReportingOverflow(by: 10)
            let (sum, isLarger) = shifted.addingReportingOverflow(UInt(digit) - 0x30)
            guard !isLarge, !isLarger else { throw .excessive(String(Substring(first))) }
            count = sum
        }
        self.init(Cardinal(count))
    }

    private static func tokens(_ values: some Swift.Sequence<IETF.RFC.`9110`.Field.Value>) -> [String] {
        values.flatMap { value in
            value.text.utf8.split(separator: UInt8(ascii: ",")).map { String(Substring(trimmed($0))) }
        }
    }

    private static func trimmed(_ element: Substring.UTF8View) -> Substring.UTF8View {
        var token = element.drop(while: isBlank)
        while let last = token.last, isBlank(last) { token.removeLast() }
        return token
    }

    private static func numeral(_ token: Substring.UTF8View) -> Substring.UTF8View {
        token.drop { $0 == 0x30 }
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
