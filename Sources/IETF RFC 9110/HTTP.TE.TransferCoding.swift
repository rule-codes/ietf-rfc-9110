import Byte

extension IETF.RFC.`9110`.TE {

    @frozen public struct TransferCoding: Hashable {

        public let name: IETF.RFC.`9110`.Token

        public let parameters: [IETF.RFC.`9110`.Parameter]

        public let weight: IETF.RFC.`9110`.Negotiation.QualityValue

        public init(
            name: IETF.RFC.`9110`.Token,
            parameters: [IETF.RFC.`9110`.Parameter] = [],
            weight: IETF.RFC.`9110`.Negotiation.QualityValue = .default
        ) {
            self.name = name
            self.parameters = parameters
            self.weight = weight
        }
    }
}

extension IETF.RFC.`9110`.TE.TransferCoding {

    static func scan(_ scanner: inout IETF.RFC.`9110`.Field.Scanner) -> Self? {
        guard let name = scanner.token(), var parameters = scanner.parameters() else { return nil }
        var weight = IETF.RFC.`9110`.Negotiation.QualityValue.default
        if let index = parameters.firstIndex(where: { $0.name.folded == "q" }) {
            guard index == parameters.index(before: parameters.endIndex),
                let parsed = IETF.RFC.`9110`.Negotiation.QualityValue(text: parameters[index].value)
            else { return nil }
            weight = parsed
            _ = parameters.popLast()
        }
        return Self(name: name, parameters: parameters, weight: weight)
    }
}

extension IETF.RFC.`9110`.TE.TransferCoding {

    var written: [Byte] {
        var written = [Byte](utf8: name.description)
        for parameter in parameters {
            written += IETF.RFC.`9110`.Field.Scanner.written(parameter)
        }
        if weight != .default { written += [Byte](utf8: ";q=\(weight)") }
        return written
    }
}

extension IETF.RFC.`9110`.TE.TransferCoding: CustomStringConvertible {

    public var description: String {
        String(decoding: written, as: UTF8.self)
    }
}
