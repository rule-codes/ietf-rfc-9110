import Byte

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
            let decoded = String(decoding: text, as: UTF8.self)
            let isText = decoded.utf8.elementsEqual(text)
            contents.append(isText ? .text(decoded) : .octets(text.map(Byte.init(bitPattern:))))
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

extension IETF.RFC.`9110`.Comment {

    var written: [Byte] {
        var result = [UInt8]([0x28])
        func escape(_ text: some Swift.Sequence<UInt8>) {
            for byte in text {
                if byte == 0x28 || byte == 0x29 || byte == 0x5C { result.append(0x5C) }
                result.append(IETF.RFC.`9110`.Field.Scanner.isText(byte) ? byte : 0x20)
            }
        }
        for content in contents {
            switch content {
            case .text(let text): escape(text.utf8)
            case .octets(let octets): escape(octets.map { $0.bitPattern })
            case .comment(let comment): result += comment.written.map { $0.bitPattern }
            }
        }
        result.append(0x29)
        return result.map(Byte.init(bitPattern:))
    }
}

extension IETF.RFC.`9110`.Comment: CustomStringConvertible {

    public var description: String {
        String(decoding: written, as: UTF8.self)
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(comment: IETF.RFC.`9110`.Comment) {
        self.init(unchecked: comment.written)
    }
}

extension IETF.RFC.`9110`.Comment: Swift.Sendable {}
