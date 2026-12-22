#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Either
    import Pair
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.Authentication.Credentials {

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`9110`.Authentication.Credentials {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }
    }

    extension IETF.RFC.`9110`.Authentication.Credentials.Coder {
        public typealias Failure = IETF.RFC.`9110`.Authentication.Credentials.Error

        @Coder::Coder.Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, IETF.RFC.`9110`.Authentication.Credentials, Failure>
                & Serializing<IETF.RFC.`9110`.Authentication.Credentials, Buffer, Failure>
        {
            Coder::Coder.Witness(Input.self, Buffer.self) {
                IETF.RFC.`9110`.OWS.Coder()
                IETF.RFC.`9110`.Token.Coder()
                IETF.RFC.`9110`.RWS.Coder()
                IETF.RFC.`9110`.Authentication.Credentials.Remainder.Coder()
            }
            .map(
                to: { output in
                    IETF.RFC.`9110`.Authentication.Credentials(scheme: .init(output.first.description), token: output.second)
                },
                from: { .init(IETF.RFC.`9110`.Token(unchecked: $0.scheme.name), $0.token) }
            )
            .failure { failure -> Failure in
                switch failure {
                case .left(.left(let error)): .expectedScheme(error)
                default: .expectedToken
                }
            }
        }
    }

    extension IETF.RFC.`9110`.Authentication.Credentials {
        public static func parse(_ headerValue: String) -> Self? {
            var input = ArraySlice([Byte](utf8: headerValue))
            do throws(Error) {
                return try coder.parse(&input)
            } catch {
                return nil
            }
        }
    }
#endif
