extension IETF.RFC.`9110` {

    @frozen public struct Comment: Hashable {

        public var contents: [Content]

        public init(_ contents: [Content]) {
            self.contents = contents
        }
    }
}

extension IETF.RFC.`9110`.Comment {

    public init?(_ value: IETF.RFC.`9110`.Field.Value) {
        var scanner = IETF.RFC.`9110`.Field.Scanner(value)
        guard let comment = Self.scan(&scanner), scanner.isAtEnd else { return nil }
        self = comment
    }

    static func scan(_ scanner: inout IETF.RFC.`9110`.Field.Scanner, depth: Int = 0) -> Self? {
        guard depth < 32, scanner.consume(0x28) else { return nil }
        var contents: [Content] = []
        var text: [UInt8] = []
        func flush() {
            guard !text.isEmpty else { return }
            contents.append(.text(String(decoding: text, as: UTF8.self)))
            text = []
        }
        while let byte = scanner.peek() {
            switch byte {
            case 0x28:
                flush()
                guard let nested = scan(&scanner, depth: depth + 1) else { return nil }
                contents.append(.comment(nested))

            case 0x29:
                _ = scanner.next()
                flush()
                return Self(contents)

            case 0x5C:
                _ = scanner.next()
                guard let escaped = scanner.next(), IETF.RFC.`9110`.Field.Scanner.isText(escaped) else { return nil }
                text.append(escaped)

            default:
                guard IETF.RFC.`9110`.Field.Scanner.isText(byte) else { return nil }
                _ = scanner.next()
                text.append(byte)
            }
        }
        return nil
    }
}

extension IETF.RFC.`9110`.Comment: CustomStringConvertible {

    public var description: String {
        var result = "("
        for content in contents {
            switch content {
            case .text(let text):
                var escaped: [UInt8] = []
                for byte in text.utf8 {
                    if byte == 0x28 || byte == 0x29 || byte == 0x5C { escaped.append(0x5C) }
                    escaped.append(IETF.RFC.`9110`.Field.Scanner.isText(byte) ? byte : 0x20)
                }
                result += String(decoding: escaped, as: UTF8.self)

            case .comment(let comment):
                result += comment.description
            }
        }
        return result + ")"
    }
}

extension IETF.RFC.`9110`.Comment: Swift.Sendable {}
