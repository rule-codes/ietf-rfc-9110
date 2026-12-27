public import Byte

extension IETF.RFC.`9110`.Expect {

    @frozen public struct Expectation: Hashable {

        public let name: IETF.RFC.`9110`.Token

        private let storage: IETF.RFC.`9110`.Field.Value.Storage?

        public let parameters: [IETF.RFC.`9110`.Parameter]

        public init(name: IETF.RFC.`9110`.Token) {
            self.name = name
            self.storage = nil
            self.parameters = []
        }

        public init(name: IETF.RFC.`9110`.Token, value: String, parameters: [IETF.RFC.`9110`.Parameter] = []) {
            self.name = name
            self.storage = .text(value)
            self.parameters = parameters
        }

        public init(name: IETF.RFC.`9110`.Token, octets: [Byte], parameters: [IETF.RFC.`9110`.Parameter] = []) {
            self.name = name
            self.storage = .init(octets)
            self.parameters = parameters
        }
    }
}

extension IETF.RFC.`9110`.Expect.Expectation {

    public var value: String? {
        storage?.text
    }

    public var octets: [Byte]? {
        storage?.bytes
    }

    public var isContinue: Bool {
        name.folded == "100-continue" && storage == nil
    }

    static func scan(_ scanner: inout IETF.RFC.`9110`.Field.Scanner) -> Self? {
        guard let name = scanner.token() else { return nil }
        guard scanner.consume(0x3D) else { return Self(name: name) }
        guard let octets = scanner.word(), let parameters = scanner.parameters() else { return nil }
        return Self(name: name, octets: octets, parameters: parameters)
    }

    var written: [Byte] {
        var written = [Byte](utf8: name.description)
        guard let octets else { return written }
        written.append(Byte(bitPattern: 0x3D))
        written += IETF.RFC.`9110`.Field.Scanner.written(octets)
        for parameter in parameters {
            written += IETF.RFC.`9110`.Field.Scanner.written(parameter)
        }
        return written
    }
}

extension IETF.RFC.`9110`.Expect.Expectation: CustomStringConvertible {

    public var description: String {
        String(decoding: written, as: UTF8.self)
    }
}
