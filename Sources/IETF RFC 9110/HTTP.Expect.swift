import Byte

extension IETF.RFC.`9110` {

    @frozen public struct Expect: Hashable {

        public var expectations: [Expectation]

        public init(_ expectations: [Expectation]) {
            self.expectations = expectations
        }
    }
}

extension IETF.RFC.`9110`.Expect {

    public static var `continue`: Self {
        Self([Expectation(name: IETF.RFC.`9110`.Token(unchecked: "100-continue"))])
    }

    public init?(_ value: IETF.RFC.`9110`.Field.Value) {
        var scanner = IETF.RFC.`9110`.Field.Scanner(value)
        guard let expectations = scanner.list(Expectation.scan) else { return nil }
        self.init(expectations)
    }

    public func expectsContinue(in version: IETF.RFC.`9110`.Version) -> Bool {
        (version.major, version.minor) >= (1, 1) && expectations.contains(where: { $0.isContinue })
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(expect: IETF.RFC.`9110`.Expect) {
        self.init(unchecked: [Byte](expect.expectations.map { $0.written }.joined(separator: [Byte](utf8: ", "))))
    }
}
