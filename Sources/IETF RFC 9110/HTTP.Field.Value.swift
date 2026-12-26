public import Byte

extension IETF.RFC.`9110`.Field {

    @frozen public struct Value {

        @usableFromInline let storage: Storage

        public init(_ text: String) throws(Error) {
            if let forbidden = text.utf8.first(where: Self.isForbidden) {
                throw .invalidFieldValue(value: text, reason: Self.reason(for: forbidden))
            }
            self.init(unchecked: Self.trimmed(text))
        }

        public init(_ bytes: [Byte]) throws(Error) {
            if let forbidden = bytes.first(where: { Self.isForbidden($0.bitPattern) }) {
                throw .invalidFieldValue(
                    value: String(decoding: bytes, as: UTF8.self),
                    reason: Self.reason(for: forbidden.bitPattern)
                )
            }
            self.init(trimming: bytes)
        }

        public init(received bytes: [Byte]) {
            guard bytes.contains(where: { Self.isForbidden($0.bitPattern) }) else {
                self.init(trimming: bytes)
                return
            }
            self.init(trimming: bytes.map { Self.isForbidden($0.bitPattern) ? Byte(bitPattern: 0x20) : $0 })
        }

        public init(unchecked text: String) {
            self.init(storage: .text(text))
        }

        @inlinable
        public init(unchecked octets: some Swift.Collection<Byte>) {
            self.init(copied: [Byte](octets))
        }

        private init(storage: Storage) {
            self.storage = storage
        }
    }
}

extension IETF.RFC.`9110`.Field.Value {

    @usableFromInline
    init(copied octets: [Byte]) {
        let text = String(decoding: octets, as: UTF8.self)
        let isText = text.utf8.elementsEqual(octets, by: { $0 == $1.bitPattern })
        self.init(storage: isText ? .text(text) : .octets(octets))
    }

    private init(trimming bytes: [Byte]) {
        guard
            let first = bytes.firstIndex(where: { !Self.isWhitespace($0.bitPattern) }),
            let last = bytes.lastIndex(where: { !Self.isWhitespace($0.bitPattern) })
        else {
            self.init(unchecked: "")
            return
        }
        let isWhole = first == bytes.startIndex && last == bytes.index(before: bytes.endIndex)
        self.init(copied: isWhole ? bytes : [Byte](bytes[first...last]))
    }

    private static func trimmed(_ text: String) -> String {
        guard
            let first = text.utf8.firstIndex(where: { !isWhitespace($0) }),
            let last = text.utf8.lastIndex(where: { !isWhitespace($0) })
        else { return "" }
        let end = text.utf8.index(after: last)
        return first == text.startIndex && end == text.endIndex ? text : String(text[first..<end])
    }

    private static func isWhitespace(_ octet: UInt8) -> Bool {
        octet == 0x20 || octet == 0x09
    }

    private static func isForbidden(_ octet: UInt8) -> Bool {
        octet == 0x0D || octet == 0x0A || octet == 0x00
    }

    private static func reason(for forbidden: UInt8) -> String {
        switch forbidden {
        case 0x0D: "Header field value contains CR (carriage return) character, forbidden by RFC 9110 §5.5"
        case 0x0A: "Header field value contains LF (line feed) character, forbidden by RFC 9110 §5.5"
        default: "Header field value contains NUL character, forbidden by RFC 9110 §5.5"
        }
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public var bytes: [Byte] {
        switch storage {
        case .text(let text): [Byte](utf8: text)
        case .octets(let octets): octets
        }
    }

    @inlinable
    public func serialize(into buffer: inout some RangeReplaceableCollection<Byte>) {
        switch storage {
        case .text(let text): buffer.append(contentsOf: text.utf8.lazy.map(Byte.init(bitPattern:)))
        case .octets(let octets): buffer.append(contentsOf: octets)
        }
    }

    public var isText: Bool {
        switch storage {
        case .text: true
        case .octets: false
        }
    }

    public var text: String {
        switch storage {
        case .text(let text): text
        case .octets(let octets): String(decoding: octets, as: UTF8.self)
        }
    }
}

extension IETF.RFC.`9110`.Field.Value: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs.storage, rhs.storage) {
        case (.text(let left), .text(let right)): left.utf8.elementsEqual(right.utf8)
        case (.octets(let left), .octets(let right)): left == right
        case (.text, .octets), (.octets, .text): false
        }
    }

    public func hash(into hasher: inout Hasher) {
        switch storage {
        case .text(let text):
            for octet in text.utf8 { hasher.combine(octet) }

        case .octets(let octets):
            for octet in octets { hasher.combine(octet.bitPattern) }
        }
        hasher.combine(0xFF as UInt8)
    }
}

extension IETF.RFC.`9110`.Field.Value: CustomStringConvertible {
    public var description: String {
        text
    }
}
