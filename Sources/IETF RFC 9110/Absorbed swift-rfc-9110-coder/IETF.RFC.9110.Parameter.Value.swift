#if Coder
    public import Byte
    public import Coder
    public import Cursor

    extension IETF.RFC.`9110`.Parameter {
        @frozen public struct Value<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }
    }

    extension IETF.RFC.`9110`.Parameter.Value {
        public typealias Output = String

        public typealias Failure = IETF.RFC.`9110`.Parameter.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> String {
            let octets = try IETF.RFC.`9110`.Parameter.Octets<Input, Buffer>().parse(&input)
            let value = String(decoding: octets.map { $0.bitPattern }, as: UTF8.self)
            guard value.utf8.elementsEqual(octets, by: { $0 == $1.bitPattern }) else {
                throw .invalidValue(.invalidEncoding)
            }
            return value
        }

        public borrowing func serialize(_ output: String, into buffer: inout Buffer) throws(Failure) {
            try IETF.RFC.`9110`.Parameter.Octets<Input, Buffer>().serialize([Byte](utf8: output), into: &buffer)
        }
    }

    extension IETF.RFC.`9110`.Parameter.Value: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`9110`.Parameter.Value: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
