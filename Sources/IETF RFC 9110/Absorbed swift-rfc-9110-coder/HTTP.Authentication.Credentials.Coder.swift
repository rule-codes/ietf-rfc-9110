#if Coder
    public import Byte
    public import Coder
    public import Cursor

    extension IETF.RFC.`9110`.Authentication.Credentials {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`9110`.Authentication.Credentials.Coder {
        public typealias Output = IETF.RFC.`9110`.Authentication.Credentials

        public typealias Failure = IETF.RFC.`9110`.Authentication.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let scheme = try IETF.RFC.`9110`.Authentication.Reader<Input>.scheme(&input)
            return .init(scheme: scheme, payload: try IETF.RFC.`9110`.Authentication.Reader<Input>.payload(&input))
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            try IETF.RFC.`9110`.Authentication.Writer.check(output.scheme, output.payload)
            IETF.RFC.`9110`.Authentication.Writer.write(output.written, into: &buffer)
        }
    }

    extension IETF.RFC.`9110`.Authentication.Credentials {
        public static func parse(_ headerValue: String) -> Self? {
            var input = ArraySlice([Byte](utf8: headerValue))
            do throws(IETF.RFC.`9110`.Authentication.Error) {
                let output = try coder.parse(&input)
                _ = IETF.RFC.`9110`.Whitespace.skip(&input)
                return input.isEmpty ? output : nil
            } catch {
                return nil
            }
        }
    }

    extension IETF.RFC.`9110`.Authentication.Credentials.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`9110`.Authentication.Credentials.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
