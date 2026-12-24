extension IETF.RFC.`9110`.Upgrade {

    @frozen public struct `Protocol`: Hashable {

        public let name: IETF.RFC.`9110`.Token

        public let version: IETF.RFC.`9110`.Token?

        public init(name: IETF.RFC.`9110`.Token, version: IETF.RFC.`9110`.Token? = nil) {
            self.name = name
            self.version = version
        }
    }
}

extension IETF.RFC.`9110`.Upgrade.`Protocol` {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.name.folded == rhs.name.folded && lhs.version == rhs.version
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(name.folded)
        hasher.combine(version)
    }

    static func scan(_ scanner: inout IETF.RFC.`9110`.Field.Scanner) -> Self? {
        guard let name = scanner.token() else { return nil }
        guard scanner.consume(0x2F) else { return Self(name: name) }
        guard let version = scanner.token() else { return nil }
        return Self(name: name, version: version)
    }
}

extension IETF.RFC.`9110`.Upgrade.`Protocol`: CustomStringConvertible {

    public var description: String {
        version.map { "\(name)/\($0)" } ?? name.description
    }
}
