#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Either
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.Negotiation.Weight {

        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`9110`.Negotiation.Weight.Coder {

        public typealias Failure = IETF.RFC.`9110`.Negotiation.Weight.Error

        @Coder::Coder.Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, IETF.RFC.`9110`.Negotiation.QualityValue, Failure>
                & Serializing<IETF.RFC.`9110`.Negotiation.QualityValue, Buffer, Failure>
        {
            Coder::Coder.Witness(Input.self, Buffer.self) {
                IETF.RFC.`9110`.OWS.Coder()
                Coder::Coder.First.Literal<Input, Buffer>([Byte](utf8: ";"))
                IETF.RFC.`9110`.OWS.Coder()
                Coder::Coder.First.Where<Input, Buffer>(expected: "q") { $0.bitPattern == 0x71 || $0.bitPattern == 0x51 }
                    .map(to: { _ in () }, from: { Byte(bitPattern: 0x71) })
                Coder::Coder.First.Literal<Input, Buffer>([Byte](utf8: "="))
                IETF.RFC.`9110`.Negotiation.QualityValue.Coder()
            }
            .failure { failure -> Failure in
                switch failure {
                case .right(let error): .quality(error)
                default: .expectedWeight
                }
            }
        }
    }

    extension IETF.RFC.`9110`.Negotiation.Weight.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`9110`.Negotiation.Weight.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
