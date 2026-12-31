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
            let mark = input.checkpoint
            var count = 0
            while let byte = input.next(), IETF.RFC.`9110`.Token.isTchar(byte.bitPattern) { count += 1 }
            input.seek(to: mark)
            guard count > 0 else { throw .empty }
            let text = String(unsafeUninitializedCapacity: count) { buffer in
                var index = 0
                while index < count, let byte = input.next() {
                    unsafe buffer[index] = byte.bitPattern
                    index += 1
                }
                return index
            }
            return IETF.RFC.`9110`.Token(unchecked: text)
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

    extension IETF.RFC.`9110`.Token.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`9110`.Token.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
