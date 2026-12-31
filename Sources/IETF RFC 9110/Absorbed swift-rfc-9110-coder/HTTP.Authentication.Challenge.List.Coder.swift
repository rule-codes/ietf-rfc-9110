#if Coder
    public import Byte
    public import Coder
    public import Cursor

    extension IETF.RFC.`9110`.Authentication.Challenge.List {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`9110`.Authentication.Challenge.List.Coder {
        public typealias Output = [IETF.RFC.`9110`.Authentication.Challenge]

        public typealias Failure = IETF.RFC.`9110`.Authentication.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            var challenges: Output = []
            while true {
                _ = IETF.RFC.`9110`.Whitespace.skip(&input)
                if IETF.RFC.`9110`.Authentication.Reader<Input>.consume(0x2C, &input) { continue }
                if IETF.RFC.`9110`.Authentication.Reader<Input>.isAtEnd(&input) { return challenges }
                challenges.append(try IETF.RFC.`9110`.Authentication.Challenge.Coder<Input, Buffer>().parse(&input))
                _ = IETF.RFC.`9110`.Whitespace.skip(&input)
                guard IETF.RFC.`9110`.Authentication.Reader<Input>.isElementEnd(&input) else { throw .expectedEnd }
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            for challenge in output {
                try IETF.RFC.`9110`.Authentication.Writer.check(challenge.scheme, challenge.payload)
            }
            IETF.RFC.`9110`.Authentication.Writer.write(IETF.RFC.`9110`.Authentication.Challenge.written(of: output), into: &buffer)
        }
    }

    extension IETF.RFC.`9110`.Authentication.Challenge {
        public static func parse(list headerValue: String) -> [Self]? {
            var input = ArraySlice([Byte](utf8: headerValue))
            do throws(IETF.RFC.`9110`.Authentication.Error) {
                return try List.coder.parse(&input)
            } catch {
                return nil
            }
        }
    }

    extension IETF.RFC.`9110`.Authentication.Challenge.List.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`9110`.Authentication.Challenge.List.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
