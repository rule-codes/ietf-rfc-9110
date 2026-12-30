extension IETF.RFC.`9110` {

    @frozen public struct Trailer: Hashable {

        public var names: [Field.Name]

        public init(_ names: [Field.Name]) {
            self.names = names
        }
    }
}

extension IETF.RFC.`9110`.Trailer {

    public init?(_ value: IETF.RFC.`9110`.Field.Value) {
        var scanner = IETF.RFC.`9110`.Field.Scanner(value)
        guard let names = scanner.list({ $0.token().map { IETF.RFC.`9110`.Field.Name(unchecked: $0.description) } }) else {
            return nil
        }
        self.init(names)
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(trailer: IETF.RFC.`9110`.Trailer) {
        self.init(unchecked: trailer.names.map { $0.description }.joined(separator: ", "))
    }
}
