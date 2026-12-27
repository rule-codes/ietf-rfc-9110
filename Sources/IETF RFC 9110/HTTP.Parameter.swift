public import Byte

extension IETF.RFC.`9110` {

    @frozen public struct Parameter: Hashable {

        public let name: Token

        private var storage: Field.Value.Storage

        public init(name: Token, value: String) {
            self.name = name
            self.storage = .text(value)
        }

        public init(name: Token, octets: [Byte]) {
            self.name = name
            self.storage = .init(octets)
        }
    }
}

extension IETF.RFC.`9110`.Parameter {

    public var value: String {
        get { storage.text }
        set { storage = .text(newValue) }
    }

    public var octets: [Byte] {
        storage.bytes
    }

    public var isText: Bool {
        storage.isText
    }
}
