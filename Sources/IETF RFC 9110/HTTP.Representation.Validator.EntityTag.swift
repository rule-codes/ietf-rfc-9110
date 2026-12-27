public import Byte

extension IETF.RFC.`9110`.Representation.Validator {

    @frozen public struct EntityTag: Equatable, Hashable {

        private let storage: IETF.RFC.`9110`.Field.Value.Storage

        public let isWeak: Bool

        public init(value: String, isWeak: Bool = false) {
            self.storage = .text(value)
            self.isWeak = isWeak
        }

        public init(octets: [Byte], isWeak: Bool = false) {
            self.storage = .init(octets)
            self.isWeak = isWeak
        }
    }
}

extension IETF.RFC.`9110`.Representation.Validator.EntityTag {

    public var value: String {
        storage.text
    }

    public var octets: [Byte] {
        storage.bytes
    }

    public var isText: Bool {
        storage.isText
    }

    public var headerValue: String {
        String(decoding: written, as: UTF8.self)
    }

    var written: [Byte] {
        var written = [Byte](utf8: isWeak ? "W/\"" : "\"")
        written += octets
        written.append(Byte(bitPattern: 0x22))
        return written
    }
}

extension IETF.RFC.`9110`.Representation.Validator.EntityTag: CustomStringConvertible {
    public var description: String {
        headerValue
    }
}

extension IETF.RFC.`9110`.Representation.Validator.EntityTag {

    public static func strong(_ value: String) -> Self {
        Self(value: value, isWeak: false)
    }

    public static func weak(_ value: String) -> Self {
        Self(value: value, isWeak: true)
    }

    public static func strongCompare(_ lhs: Self, _ rhs: Self) -> Bool {
        !lhs.isWeak && !rhs.isWeak && lhs.storage == rhs.storage
    }

    public static func weakCompare(_ lhs: Self, _ rhs: Self) -> Bool {
        lhs.storage == rhs.storage
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(entityTag: IETF.RFC.`9110`.Representation.Validator.EntityTag) {
        self.init(unchecked: entityTag.written)
    }
}
