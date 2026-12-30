import Byte

extension IETF.RFC.`9110` {

    @frozen public struct Via: Hashable {

        public var members: [Member]

        public init(_ members: [Member]) {
            self.members = members
        }
    }
}

extension IETF.RFC.`9110`.Via {

    public init?(_ value: IETF.RFC.`9110`.Field.Value) {
        var scanner = IETF.RFC.`9110`.Field.Scanner(value)
        guard let members = scanner.list(Member.scan) else { return nil }
        self.init(members)
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(via: IETF.RFC.`9110`.Via) {
        self.init(unchecked: [Byte](via.members.map { $0.written }.joined(separator: [Byte](utf8: ", "))))
    }
}

extension IETF.RFC.`9110`.Via: Swift.Sendable {}
