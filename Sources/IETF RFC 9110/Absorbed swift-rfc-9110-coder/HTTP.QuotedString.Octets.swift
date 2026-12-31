#if Coder
    public import Byte
    public import Coder
    public import Cursor

    extension IETF.RFC.`9110`.QuotedString {
        @frozen public struct Octets<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }
    }

    extension IETF.RFC.`9110`.QuotedString.Octets {
        public typealias Output = [Byte]

        public typealias Failure = IETF.RFC.`9110`.QuotedString.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> [Byte] {
            let start = input.checkpoint
            guard let open = input.next(), open.bitPattern == 0x22 else {
                input.seek(to: start)
                throw .expectedOpenQuote
            }

            var octets: [Byte] = []

            while let byte = input.next() {
                if byte.bitPattern == 0x22 {
                    return octets
                }

                if byte.bitPattern == 0x5C {
                    guard let escaped = input.next() else {
                        throw .unexpectedEndOfInput
                    }
                    guard Self.isQuotedPair(escaped) else {
                        throw .invalidEscapeSequence
                    }
                    octets.append(escaped)
                    continue
                }

                guard Self.isQuotedPair(byte) else {
                    throw .invalidCharacter(byte)
                }
                octets.append(byte)
            }

            throw .unexpectedEndOfInput
        }

        public borrowing func serialize(_ output: [Byte], into buffer: inout Buffer) throws(Failure) {
            buffer.append(Byte(bitPattern: 0x22))
            for byte in output {
                switch byte.bitPattern {
                case 0x22, 0x5C:
                    buffer.append(Byte(bitPattern: 0x5C))
                    buffer.append(byte)

                case 0x09, 0x20...0x7E, 0x80...:
                    buffer.append(byte)

                default:
                    throw .invalidCharacter(byte)
                }
            }
            buffer.append(Byte(bitPattern: 0x22))
        }

        static func isQuotedPair(_ byte: Byte) -> Bool {
            byte.bitPattern == 0x09 || (0x20...0x7E).contains(byte.bitPattern) || byte.bitPattern >= 0x80
        }
    }

    extension IETF.RFC.`9110`.QuotedString.Octets: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`9110`.QuotedString.Octets: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
