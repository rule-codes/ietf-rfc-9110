import Byte

extension IETF.RFC.`9110` {

    @frozen public struct TE: Hashable {

        public var codings: [TransferCoding]

        public var acceptsTrailers: Bool

        public init(codings: [TransferCoding] = [], acceptsTrailers: Bool = false) {
            self.codings = codings
            self.acceptsTrailers = acceptsTrailers
        }
    }
}

extension IETF.RFC.`9110`.TE {

    public init?(_ value: IETF.RFC.`9110`.Field.Value) {
        var scanner = IETF.RFC.`9110`.Field.Scanner(value)
        guard let members = scanner.list(TransferCoding.scan) else { return nil }
        let isTrailers = { (coding: TransferCoding) in
            coding.name.folded == "trailers"
        }
        guard members.allSatisfy({ !isTrailers($0) || ($0.parameters.isEmpty && $0.weight == .default) }) else { return nil }
        self.init(codings: members.filter { !isTrailers($0) }, acceptsTrailers: members.contains(where: isTrailers))
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(te: IETF.RFC.`9110`.TE) {
        var members = te.acceptsTrailers ? [[Byte](utf8: "trailers")] : []
        members += te.codings.map { $0.written }
        self.init(unchecked: [Byte](members.joined(separator: [Byte](utf8: ", "))))
    }
}
