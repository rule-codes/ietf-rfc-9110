#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Either
    import Pair
    import Parser
    import Product
    import Serializer

    extension IETF.RFC.`9110`.Parameter {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`9110`.Parameter.Coder {
        public typealias Failure = IETF.RFC.`9110`.Parameter.Error

        @Coder::Coder.Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, IETF.RFC.`9110`.Parameter, Failure>
                & Serializing<IETF.RFC.`9110`.Parameter, Buffer, Failure>
        {
            Coder::Coder.Witness(Input.self, Buffer.self) {
                IETF.RFC.`9110`.Token.Coder()
                Coder::Coder.First.Literal<Input, Buffer>([Byte](utf8: "="))
                IETF.RFC.`9110`.Parameter.Octets()
            }
            .map(
                to: { output in IETF.RFC.`9110`.Parameter(name: output.first, octets: output.second) },
                from: { .init($0.name, $0.octets) }
            )
            .failure { failure -> Failure in
                switch failure {
                case .left(.left(let error)): .expectedName(error)
                case .left(.right): .expectedEquals
                case .right(let error): error
                }
            }
        }
    }

    extension IETF.RFC.`9110`.Parameter.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`9110`.Parameter.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
