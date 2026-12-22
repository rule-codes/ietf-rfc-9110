#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Repetition
    import Cardinal
    import Either
    import Pair
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.Authentication.Challenge {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`9110`.Authentication.Challenge.Coder {
        public typealias Failure = IETF.RFC.`9110`.Authentication.Challenge.Error

        @Coder::Coder.Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, IETF.RFC.`9110`.Authentication.Challenge, Failure>
                & Serializing<IETF.RFC.`9110`.Authentication.Challenge, Buffer, Failure>
        {
            Coder::Coder.Witness(Input.self, Buffer.self) {
                IETF.RFC.`9110`.OWS.Coder()
                IETF.RFC.`9110`.Token.Coder()
                Repetition(
                    0...1,
                    operation: Coder::Coder.Witness(Input.self, Buffer.self) {
                        IETF.RFC.`9110`.RWS.Coder()
                        IETF.RFC.`9110`.Field.Value.List(IETF.RFC.`9110`.Parameter.Coder())
                    }
                )
                .coder(
                    rejected: {
                        if case .left = $0 { return true }
                        return false
                    },
                    failure: { _ in .right(.delimiter) }
                )
            }
            .map(
                to: { output in
                    IETF.RFC.`9110`.Authentication.Challenge(
                        scheme: .init(output.first.description),
                        parameters: (output.second.first ?? []).dictionary
                    )
                },
                from: { challenge in
                    .init(
                        IETF.RFC.`9110`.Token(unchecked: challenge.scheme.name),
                        challenge.parameters.isEmpty ? [] : [[IETF.RFC.`9110`.Parameter].sorted(challenge.parameters)]
                    )
                }
            )
            .failure { failure -> Failure in
                switch failure {
                case .left(let error): .expectedScheme(error)
                case .right(.right(.element(let error))): .invalidParameter(error)
                case .right: .expectedParameters
                }
            }
        }
    }

    extension IETF.RFC.`9110`.Authentication.Challenge {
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
