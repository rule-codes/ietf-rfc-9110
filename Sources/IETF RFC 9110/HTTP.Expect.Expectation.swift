extension IETF.RFC.`9110`.Expect {

    @frozen public struct Expectation: Hashable {

        public let name: IETF.RFC.`9110`.Token

        public let value: String?

        public let parameters: [IETF.RFC.`9110`.Parameter]

        public init(name: IETF.RFC.`9110`.Token) {
            self.name = name
            self.value = nil
            self.parameters = []
        }

        public init(name: IETF.RFC.`9110`.Token, value: String, parameters: [IETF.RFC.`9110`.Parameter] = []) {
            self.name = name
            self.value = value
            self.parameters = parameters
        }
    }
}

extension IETF.RFC.`9110`.Expect.Expectation {

    public var isContinue: Bool {
        name.folded == "100-continue" && value == nil
    }

    static func scan(_ scanner: inout IETF.RFC.`9110`.Field.Scanner) -> Self? {
        guard let name = scanner.token() else { return nil }
        guard scanner.consume(0x3D) else { return Self(name: name) }
        guard let value = scanner.word(), let parameters = scanner.parameters() else { return nil }
        return Self(name: name, value: value, parameters: parameters)
    }
}

extension IETF.RFC.`9110`.Expect.Expectation: CustomStringConvertible {

    public var description: String {
        guard let value else { return name.description }
        return parameters.reduce(into: "\(name)=\(IETF.RFC.`9110`.Field.Scanner.written(value))") {
            $0 += ";\($1.name)=\(IETF.RFC.`9110`.Field.Scanner.written($1.value))"
        }
    }
}
