#if Coder
    public import Byte
    public import Coder
    public import Cursor

    extension IETF.RFC.`9110`.RWS {

        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public let canonical: [Byte]

            public init(canonical: [Byte] = [Byte(bitPattern: 0x20)]) {
                self.canonical = canonical
            }
        }
    }

    extension IETF.RFC.`9110`.RWS.Coder {

        public typealias Output = Void

        public typealias Failure = IETF.RFC.`9110`.RWS.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) {
            guard IETF.RFC.`9110`.Whitespace.skip(&input) > 0 else { throw .expectedWhitespace }
        }

        public borrowing func serialize(_ output: Void, into buffer: inout Buffer) throws(Failure) {
            buffer.append(contentsOf: canonical)
        }
    }

    extension IETF.RFC.`9110`.RWS.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`9110`.RWS.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
