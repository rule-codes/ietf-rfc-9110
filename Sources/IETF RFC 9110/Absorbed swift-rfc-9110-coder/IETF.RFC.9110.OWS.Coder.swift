#if Coder
    public import Byte
    public import Coder
    public import Cursor

    extension IETF.RFC.`9110`.OWS {

        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public let canonical: [Byte]

            public init(canonical: [Byte] = []) {
                self.canonical = canonical
            }
        }
    }

    extension IETF.RFC.`9110`.OWS.Coder {

        public typealias Output = Void

        public typealias Failure = Never

        public borrowing func parse(_ input: inout Input) {
            _ = IETF.RFC.`9110`.Whitespace.skip(&input)
        }

        public borrowing func serialize(_ output: Void, into buffer: inout Buffer) {
            buffer.append(contentsOf: canonical)
        }
    }

    extension IETF.RFC.`9110`.OWS.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`9110`.OWS.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
