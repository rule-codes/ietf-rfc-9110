extension IETF.RFC.`9110` {

    @frozen public struct Product: Hashable {

        public let name: Token

        public let version: Token?

        public init(name: Token, version: Token? = nil) {
            self.name = name
            self.version = version
        }
    }
}

extension IETF.RFC.`9110`.Product {

    static func scan(_ scanner: inout IETF.RFC.`9110`.Field.Scanner) -> Self? {
        guard let name = scanner.token() else { return nil }
        guard scanner.consume(0x2F) else { return Self(name: name) }
        guard let version = scanner.token() else { return nil }
        return Self(name: name, version: version)
    }
}

extension IETF.RFC.`9110`.Product: CustomStringConvertible {

    public var description: String {
        version.map { "\(name)/\($0)" } ?? name.description
    }
}
