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

    extension IETF.RFC.`9110`.MediaType {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`9110`.MediaType.Coder {
        public typealias Failure = IETF.RFC.`9110`.MediaType.Error

        @Coder::Coder.Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, IETF.RFC.`9110`.MediaType, Failure>
                & Serializing<IETF.RFC.`9110`.MediaType, Buffer, Failure>
        {
            Coder::Coder.Witness(Input.self, Buffer.self) {
                IETF.RFC.`9110`.OWS.Coder()
                IETF.RFC.`9110`.Token.Coder()
                Coder::Coder.First.Literal<Input, Buffer>([Byte](utf8: "/"))
                IETF.RFC.`9110`.Token.Coder()
                Repetition(0..., operation: IETF.RFC.`9110`.Parameter.Prefixed())
                    .coder(
                        rejected: {
                            if case .expectedPrefix = $0 { return true }
                            return false
                        },
                        failure: { _ in .expectedName(.empty) }
                    )
            }
            .map(
                to: { output in
                    IETF.RFC.`9110`.MediaType(output.first.first.description, output.first.second.description, parameters: output.second.dictionary)
                },
                from: {
                    .init(
                        .init(IETF.RFC.`9110`.Token(unchecked: $0.type), IETF.RFC.`9110`.Token(unchecked: $0.subtype)),
                        [IETF.RFC.`9110`.Parameter].sorted($0.parameters)
                    )
                }
            )
            .mapFailure { failure -> Failure in
                switch failure {
                case .left(.left(.left(let error))): .expectedType(error)
                case .left(.left(.right)): .expectedSlash
                case .left(.right(let error)): .expectedSubtype(error)
                case .right(let error): .invalidParameter(error)
                }
            }
        }
    }

    extension IETF.RFC.`9110`.MediaType {
        public static func parse(_ string: String) -> Self? {
            var input = [Byte](utf8: string)[...]
            do throws(Error) {
                return try coder.parse(&input)
            } catch {
                return nil
            }
        }

        public func matches(_ pattern: String) -> Bool {
            guard let pattern = Self.parse(pattern) else {
                return false
            }
            return matches(pattern)
        }
    }

    extension IETF.RFC.`9110`.MediaType: LosslessStringConvertible {
        public init?(_ description: String) {
            guard let parsed = Self.parse(description) else { return nil }
            self = parsed
        }
    }
#endif
