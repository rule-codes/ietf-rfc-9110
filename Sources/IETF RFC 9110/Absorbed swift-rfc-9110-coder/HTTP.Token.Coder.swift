#if Coder
    public import Byte
    public import Coder
    public import Cursor

    extension IETF.RFC.`9110`.Token {

        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`9110`.Token.Coder {

        public typealias Output = IETF.RFC.`9110`.Token

        public typealias Failure = IETF.RFC.`9110`.Token.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> IETF.RFC.`9110`.Token {
            var bytes: [UInt8] = []
            while true {
                let mark = input.checkpoint
                guard let byte = input.next(), IETF.RFC.`9110`.Token.isTchar(byte.bitPattern) else {
                    input.seek(to: mark)
                    break
                }
                bytes.append(byte.bitPattern)
            }
            guard !bytes.isEmpty else { throw .empty }
            return IETF.RFC.`9110`.Token(unchecked: String(decoding: bytes, as: UTF8.self))
        }

        public borrowing func serialize(_ output: IETF.RFC.`9110`.Token, into buffer: inout Buffer) throws(Failure) {
            let utf8 = output.utf8
            guard !utf8.isEmpty else { throw .empty }
            for byte in utf8 {
                guard IETF.RFC.`9110`.Token.isTchar(byte) else { throw .invalidCharacter(byte) }
                buffer.append(Byte(bitPattern: byte))
            }
        }
    }
#endif
