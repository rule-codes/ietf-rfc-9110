#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Either
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.Parameter {
        @frozen public struct Prefixed<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }
    }

    extension IETF.RFC.`9110`.Parameter.Prefixed {
        public typealias Failure = IETF.RFC.`9110`.Parameter.Error

        @Coder::Coder.Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, IETF.RFC.`9110`.Parameter, Failure>
                & Serializing<IETF.RFC.`9110`.Parameter, Buffer, Failure>
        {
            Coder::Coder.Witness(Input.self, Buffer.self) {
                IETF.RFC.`9110`.OWS.Coder()
                Coder::Coder.First.Literal<Input, Buffer>([Byte](utf8: ";"))
                IETF.RFC.`9110`.OWS.Coder(canonical: [Byte](utf8: " "))
                IETF.RFC.`9110`.Parameter.Coder()
            }
            .mapFailure { failure -> Failure in
                switch failure {
                case .right(let error): error
                default: .expectedPrefix
                }
            }
        }
    }
#endif
