extension IETF.RFC.`9110`.Authentication {

    @frozen public struct Token68: Hashable, Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(Error) {
            var content = 0
            var padded = false
            for byte in rawValue.utf8 {
                if byte == 0x3D, content > 0 {
                    padded = true
                } else if !padded, Self.isContent(byte) {
                    content += 1
                } else {
                    throw .invalidCharacter(byte)
                }
            }
            guard content > 0 else { throw .empty }
            self.rawValue = rawValue
        }

        public init(unchecked rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`9110`.Authentication.Token68 {

    static func isContent(_ byte: UInt8) -> Bool {
        switch byte {
        case 0x2B, 0x2D, 0x2E, 0x2F, 0x30...0x39, 0x41...0x5A, 0x5F, 0x61...0x7A, 0x7E:
            true

        default:
            false
        }
    }
}

extension IETF.RFC.`9110`.Authentication.Token68: CustomStringConvertible {
    public var description: String {
        rawValue
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`9110`.Authentication.Token68: Codable {
        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let text = try container.decode(String.self)
            do throws(Error) {
                try self.init(text)
            } catch {
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "not a token68")
            }
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(rawValue)
        }
    }
#endif
