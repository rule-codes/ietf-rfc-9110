extension IETF.RFC.`9110` {

    @frozen public struct Allow: Hashable {

        public var methods: [Method]

        public init(_ methods: [Method]) {
            self.methods = methods
        }
    }
}

extension IETF.RFC.`9110`.Allow {

    public init?(_ value: IETF.RFC.`9110`.Field.Value) {
        var scanner = IETF.RFC.`9110`.Field.Scanner(value)
        guard let methods = scanner.list({ $0.token().map { IETF.RFC.`9110`.Method(token: $0) } }) else { return nil }
        self.init(methods)
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(allow: IETF.RFC.`9110`.Allow) {
        self.init(unchecked: allow.methods.map { $0.description }.joined(separator: ", "))
    }
}
