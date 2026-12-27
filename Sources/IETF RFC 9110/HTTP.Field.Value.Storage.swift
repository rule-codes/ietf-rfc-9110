public import Byte

extension IETF.RFC.`9110`.Field.Value {
    @frozen @usableFromInline enum Storage: Sendable {
        case text(String)
        case octets([Byte])
    }
}

extension IETF.RFC.`9110`.Field.Value.Storage {

    init(_ octets: [Byte]) {
        let text = String(decoding: octets, as: UTF8.self)
        self = text.utf8.elementsEqual(octets, by: { $0 == $1.bitPattern }) ? .text(text) : .octets(octets)
    }

    var bytes: [Byte] {
        switch self {
        case .text(let text): [Byte](utf8: text)
        case .octets(let octets): octets
        }
    }

    var text: String {
        switch self {
        case .text(let text): text
        case .octets(let octets): String(decoding: octets, as: UTF8.self)
        }
    }

    var isText: Bool {
        switch self {
        case .text: true
        case .octets: false
        }
    }
}

extension IETF.RFC.`9110`.Field.Value.Storage: Hashable {

    @usableFromInline static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case (.text(let left), .text(let right)): left.utf8.elementsEqual(right.utf8)
        case (.octets(let left), .octets(let right)): left == right
        case (.text, .octets), (.octets, .text): false
        }
    }

    @usableFromInline func hash(into hasher: inout Hasher) {
        switch self {
        case .text(let text):
            for octet in text.utf8 { hasher.combine(octet) }

        case .octets(let octets):
            for octet in octets { hasher.combine(octet.bitPattern) }
        }
        hasher.combine(0xFF as UInt8)
    }
}
