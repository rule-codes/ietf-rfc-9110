extension IETF.RFC.`9110` {

    @frozen public struct Upgrade: Hashable {

        public var protocols: [`Protocol`]

        public init(_ protocols: [`Protocol`]) {
            self.protocols = protocols
        }
    }
}

extension IETF.RFC.`9110`.Upgrade {

    public init?(_ value: IETF.RFC.`9110`.Field.Value) {
        var scanner = IETF.RFC.`9110`.Field.Scanner(value)
        guard let protocols = scanner.list(`Protocol`.scan) else { return nil }
        self.init(protocols)
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(upgrade: IETF.RFC.`9110`.Upgrade) {
        self.init(unchecked: upgrade.protocols.map { $0.description }.joined(separator: ", "))
    }
}
