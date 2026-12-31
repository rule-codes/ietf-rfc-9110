#if Coder
    public import Byte
    public import Coder
    public import Cursor

    extension IETF.RFC.`9110`.Field.Value.Delimiter {

        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public let canonical: [Byte]

            public init(canonical: [Byte] = [Byte(bitPattern: 0x2C), Byte(bitPattern: 0x20)]) {
                self.canonical = canonical
            }
        }
    }

    extension IETF.RFC.`9110`.Field.Value.Delimiter.Coder {

        public typealias Output = Void

        public typealias Failure = IETF.RFC.`9110`.Field.Value.Delimiter.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) {
            var commas = 0
            while true {
                let mark = input.checkpoint
                _ = IETF.RFC.`9110`.Whitespace.skip(&input)
                guard let byte = input.next(), byte.bitPattern == 0x2C else {
                    input.seek(to: mark)
                    break
                }
                commas += 1
            }
            guard commas > 0 else { throw .expectedComma }
            _ = IETF.RFC.`9110`.Whitespace.skip(&input)
        }

        public borrowing func serialize(_ output: Void, into buffer: inout Buffer) throws(Failure) {
            buffer.append(contentsOf: canonical)
        }
    }

    extension IETF.RFC.`9110`.Field.Value.Delimiter.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`9110`.Field.Value.Delimiter.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
