import Byte

extension IETF.RFC.`9110`.Field {

    struct Scanner {

        private let bytes: [UInt8]

        private var index = 0

        init(_ value: IETF.RFC.`9110`.Field.Value) {
            self.bytes = value.bytes.map { $0.bitPattern }
        }
    }
}

extension IETF.RFC.`9110`.Field.Scanner {

    var isAtEnd: Bool {
        index >= bytes.count
    }

    func peek() -> UInt8? {
        index < bytes.count ? bytes[index] : nil
    }

    mutating func next() -> UInt8? {
        guard let byte = peek() else { return nil }
        index &+= 1
        return byte
    }

    mutating func consume(_ byte: UInt8) -> Bool {
        guard peek() == byte else { return false }
        index &+= 1
        return true
    }

    @discardableResult
    mutating func skipWhitespace() -> Bool {
        let start = index
        while peek() == 0x20 || peek() == 0x09 { index &+= 1 }
        return index != start
    }

    mutating func token() -> IETF.RFC.`9110`.Token? {
        let start = index
        while let byte = peek(), IETF.RFC.`9110`.Token.isTchar(byte) { index &+= 1 }
        guard index != start else { return nil }
        return IETF.RFC.`9110`.Token(unchecked: text(from: start))
    }

    mutating func digits() -> String {
        let start = index
        while let byte = peek(), (0x30...0x39).contains(byte) { index &+= 1 }
        return text(from: start)
    }

    private func text(from start: Int) -> String {
        String(decoding: bytes.dropFirst(max(0, start)).prefix(max(0, index &- start)), as: UTF8.self)
    }

    private mutating func quotedOctets() -> [Byte]? {
        var text: [UInt8] = []
        while let byte = next() {
            switch byte {
            case 0x22:
                return text.map(Byte.init(bitPattern:))

            case 0x5C:
                guard let escaped = next(), Self.isText(escaped) else { return nil }
                text.append(escaped)

            default:
                guard Self.isText(byte) else { return nil }
                text.append(byte)
            }
        }
        return nil
    }

    mutating func word() -> [Byte]? {
        consume(0x22) ? quotedOctets() : token().map { [Byte](utf8: $0.description) }
    }

    mutating func parameters() -> [IETF.RFC.`9110`.Parameter]? {
        var parameters: [IETF.RFC.`9110`.Parameter] = []
        while true {
            let mark = index
            skipWhitespace()
            guard consume(0x3B) else {
                index = mark
                return parameters
            }
            skipWhitespace()
            guard let name = token() else { continue }
            skipWhitespace()
            guard consume(0x3D) else { return nil }
            skipWhitespace()
            guard let octets = word() else { return nil }
            parameters.append(IETF.RFC.`9110`.Parameter(name: name, octets: octets))
        }
    }

    mutating func list<Element>(_ element: (inout Self) -> Element?) -> [Element]? {
        var elements: [Element] = []
        while true {
            skipWhitespace()
            if consume(0x2C) { continue }
            if isAtEnd { return elements }
            guard let parsed = element(&self) else { return nil }
            elements.append(parsed)
            skipWhitespace()
            guard isAtEnd || consume(0x2C) else { return nil }
        }
    }

    static func isText(_ byte: UInt8) -> Bool {
        byte == 0x09 || (0x20...0x7E).contains(byte) || byte >= 0x80
    }

    static func written(_ word: [Byte]) -> [Byte] {
        guard word.isEmpty || !word.allSatisfy({ IETF.RFC.`9110`.Token.isTchar($0.bitPattern) }) else { return word }
        var escaped: [UInt8] = [0x22]
        for byte in word.map({ $0.bitPattern }) {
            if byte == 0x22 || byte == 0x5C { escaped.append(0x5C) }
            escaped.append(isText(byte) ? byte : 0x20)
        }
        escaped.append(0x22)
        return escaped.map(Byte.init(bitPattern:))
    }

    static func written(_ parameter: IETF.RFC.`9110`.Parameter) -> [Byte] {
        var written = [Byte](utf8: ";\(parameter.name)=")
        written += Self.written(parameter.octets)
        return written
    }
}
