import Byte

extension IETF.RFC.`9110`.Authentication {

    @frozen public struct Parameters: Hashable {

        public private(set) var elements: [IETF.RFC.`9110`.Parameter]

        public init() {
            self.elements = []
        }

        public init(_ elements: some Swift.Sequence<IETF.RFC.`9110`.Parameter>) throws(Error) {
            self.init()
            for element in elements {
                try append(element)
            }
        }
    }
}

extension IETF.RFC.`9110`.Authentication.Parameters {

    public init(_ pairs: KeyValuePairs<String, String>) throws(Error) {
        self.init()
        for (name, value) in pairs {
            let token: IETF.RFC.`9110`.Token
            do throws(IETF.RFC.`9110`.Token.Error) {
                token = try IETF.RFC.`9110`.Token(name)
            } catch {
                throw .invalidName(error)
            }
            try append(IETF.RFC.`9110`.Parameter(name: token, value: value))
        }
    }

    public mutating func append(_ parameter: IETF.RFC.`9110`.Parameter) throws(Error) {
        guard self[parameter.name.description] == nil else { throw .repeated(parameter.name) }
        for byte in parameter.octets.map({ $0.bitPattern }) where byte == 0x7F || (byte < 0x20 && byte != 0x09) {
            throw .invalidValueCharacter(byte)
        }
        elements.append(parameter)
    }

    public subscript(_ name: String) -> String? {
        let folded = name.lowercased()
        return elements.first { $0.name.description.lowercased() == folded }?.value
    }

    public var isEmpty: Bool {
        elements.isEmpty
    }

    public var headerValue: String {
        String(decoding: written, as: UTF8.self)
    }

    var written: [Byte] {
        [Byte](elements.map(Self.written).joined(separator: [Byte](utf8: ", ")))
    }

    private static func written(_ parameter: IETF.RFC.`9110`.Parameter) -> [Byte] {
        let name = parameter.name.description
        let value = parameter.octets
        var written = [Byte](utf8: "\(name)=")
        let bare =
            name.lowercased() != "realm" && !value.isEmpty
            && value.allSatisfy { IETF.RFC.`9110`.Token.isTchar($0.bitPattern) }
        guard !bare else { return written + value }
        written.append(Byte(bitPattern: 0x22))
        for byte in value {
            if byte.bitPattern == 0x5C || byte.bitPattern == 0x22 {
                written.append(Byte(bitPattern: 0x5C))
            }
            written.append(byte)
        }
        written.append(Byte(bitPattern: 0x22))
        return written
    }
}

extension IETF.RFC.`9110`.Authentication.Parameters: CustomStringConvertible {
    public var description: String {
        headerValue
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`9110`.Authentication.Parameters: Codable {
        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let pairs = try container.decode([[String]].self)
            self.init()
            for pair in pairs {
                guard pair.count == 2 else {
                    throw DecodingError.dataCorruptedError(in: container, debugDescription: "not a name and a value")
                }
                do {
                    try append(.init(name: .init(pair[0]), value: pair[1]))
                } catch {
                    throw DecodingError.dataCorruptedError(in: container, debugDescription: "not an authentication parameter")
                }
            }
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            guard elements.allSatisfy({ $0.isText }) else {
                throw EncodingError.invalidValue(
                    self,
                    .init(codingPath: encoder.codingPath, debugDescription: "a value with octets that are not UTF-8")
                )
            }
            try container.encode(elements.map { [$0.name.description, $0.value] })
        }
    }
#endif
