#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.Representation.Validator.EntityTag {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`9110`.Representation.Validator.EntityTag.Coder {
        public typealias Output = IETF.RFC.`9110`.Representation.Validator.EntityTag

        public typealias Failure = IETF.RFC.`9110`.Representation.Validator.EntityTag.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            IETF.RFC.`9110`.OWS.Coder<Input, Buffer>().parse(&input)
            var isWeak = false
            var opening = input.next()
            if opening?.bitPattern == 0x57, input.next()?.bitPattern == 0x2F {
                isWeak = true
                opening = input.next()
            }
            guard opening?.bitPattern == 0x22 else {
                input.seek(to: start)
                throw .expectedOpaqueTag(.expectedOpenQuote)
            }

            var octets: [UInt8] = []
            while let byte = input.next() {
                if byte.bitPattern == 0x22 {
                    let value = String(decoding: octets, as: UTF8.self)
                    guard value.utf8.elementsEqual(octets) else {
                        input.seek(to: start)
                        throw .expectedOpaqueTag(.invalidCharacter(Byte(bitPattern: 0x80)))
                    }
                    return Output(value: value, isWeak: isWeak)
                }
                guard Self.isTagCharacter(byte.bitPattern) else {
                    input.seek(to: start)
                    throw .expectedOpaqueTag(.invalidCharacter(byte))
                }
                octets.append(byte.bitPattern)
            }

            input.seek(to: start)
            throw .expectedOpaqueTag(.unexpectedEndOfInput)
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            if let forbidden = output.value.utf8.first(where: { !Self.isTagCharacter($0) }) {
                throw .expectedOpaqueTag(.invalidCharacter(Byte(bitPattern: forbidden)))
            }
            for octet in output.headerValue.utf8 {
                buffer.append(Byte(bitPattern: octet))
            }
        }

        private static func isTagCharacter(_ octet: UInt8) -> Bool {
            octet == 0x21 || (0x23...0x7E).contains(octet) || octet >= 0x80
        }
    }

    extension IETF.RFC.`9110`.Representation.Validator.EntityTag {
        public static func parse(_ headerValue: String) -> Self? {
            var input = ArraySlice([Byte](utf8: headerValue))
            do throws(Error) {
                let tag = try coder.parse(&input)
                IETF.RFC.`9110`.OWS.Coder<ArraySlice<Byte>, [Byte]>().parse(&input)
                return input.isEmpty ? tag : nil
            } catch {
                return nil
            }
        }
    }

    extension IETF.RFC.`9110`.Representation.Validator.EntityTag: LosslessStringConvertible {
        public init?(_ description: String) {
            guard let parsed = Self.parse(description) else { return nil }
            self = parsed
        }
    }

    extension IETF.RFC.`9110`.Representation.Validator.EntityTag: Encodable, Decodable {
        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let string = try container.decode(String.self)

            guard let entityTag = Self.parse(string) else {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "Invalid entity tag: \(string)"
                )
            }

            self = entityTag
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(headerValue)
        }
    }
#endif
