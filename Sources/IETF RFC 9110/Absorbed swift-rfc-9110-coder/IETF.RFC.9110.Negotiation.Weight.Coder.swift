#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Either
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.Negotiation.Weight {

        public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`9110`.Negotiation.Weight.Coder {

        public typealias Failure = IETF.RFC.`9110`.Negotiation.Weight.Error

        @Coder::Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, IETF.RFC.`9110`.Negotiation.QualityValue, Failure>
                & Serializing<IETF.RFC.`9110`.Negotiation.QualityValue, Buffer, Failure>
        {
            Coder::Coder(Input.self, Buffer.self) {
                IETF.RFC.`9110`.OWS.Coder()
                Parser.First.Coder.Literal<Input, Buffer>([Byte](utf8: ";"))
                IETF.RFC.`9110`.OWS.Coder()
                Parser.Choice.Two(
                    Parser.First.Coder.Literal<Input, Buffer>([Byte](utf8: "q=")),
                    Parser.First.Coder.Literal<Input, Buffer>([Byte](utf8: "Q=")),
                    rejectFirst: { _ in true },
                    rejectSecond: { _ in true }
                )
                IETF.RFC.`9110`.Negotiation.QualityValue.Coder()
            }
            .mapFailure { failure -> Failure in
                switch failure {
                case .right(let error): .quality(error)
                default: .expectedWeight
                }
            }
        }
    }
#endif
