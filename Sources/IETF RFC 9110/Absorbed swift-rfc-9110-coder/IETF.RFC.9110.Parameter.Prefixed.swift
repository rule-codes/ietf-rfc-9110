#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.Parameter {
        @frozen public struct Prefixed<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }
    }

    extension IETF.RFC.`9110`.Parameter.Prefixed {
        public typealias Failure = IETF.RFC.`9110`.Parameter.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> IETF.RFC.`9110`.Parameter {
            guard IETF.RFC.`9110`.Parameter.Separators<Input, Buffer>().parse(&input) else { throw .expectedPrefix }
            let mark = input.checkpoint
            let next = input.next()
            input.seek(to: mark)
            guard let next, next.bitPattern != 0x2C else { throw .expectedPrefix }
            return try IETF.RFC.`9110`.Parameter.Coder<Input, Buffer>().parse(&input)
        }

        public borrowing func serialize(_ output: IETF.RFC.`9110`.Parameter, into buffer: inout Buffer) throws(Failure) {
            buffer.append(contentsOf: "; ".utf8.lazy.map(Byte.init(bitPattern:)))
            try IETF.RFC.`9110`.Parameter.Coder<Input, Buffer>().serialize(output, into: &buffer)
        }
    }

    extension IETF.RFC.`9110`.Parameter.Prefixed: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`9110`.Parameter.Prefixed: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
