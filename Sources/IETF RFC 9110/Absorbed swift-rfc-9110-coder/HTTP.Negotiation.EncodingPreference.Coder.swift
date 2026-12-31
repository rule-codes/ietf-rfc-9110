#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.Negotiation.EncodingPreference {
        @frozen
        public struct Coder<
            Input: Cursor.`Protocol`<Byte, Never>,
            Buffer: RangeReplaceableCollection<Byte>
        >: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`9110`.Negotiation.EncodingPreference.Coder {
        public typealias Failure = IETF.RFC.`9110`.Negotiation.Weighted<IETF.RFC.`9110`.Token.Coder<Input, Buffer>>.Error

        public var body:
            some Coding
                & Parsing<Input, IETF.RFC.`9110`.Negotiation.EncodingPreference, Failure>
                & Serializing<IETF.RFC.`9110`.Negotiation.EncodingPreference, Buffer, Failure>
        {
            return IETF.RFC.`9110`.Negotiation.Weighted(IETF.RFC.`9110`.Token.Coder<Input, Buffer>())
                .map(
                    to: {
                        IETF.RFC.`9110`.Negotiation.EncodingPreference(
                            encoding: IETF.RFC.`9110`.Representation.Encoding($0.value.description),
                            quality: $0.quality
                        )
                    },
                    from: { (value: IETF.RFC.`9110`.Token(unchecked: $0.encoding.value), quality: $0.quality) }
                )
        }
    }

    extension IETF.RFC.`9110`.Negotiation.EncodingPreference {
        public static func parse(_ headerValue: String) -> [Self] {
            var input = ArraySlice([Byte](utf8: headerValue))
            let preferences: [Self]
            do throws(IETF.RFC.`9110`.Field.Value.List<Coder<ArraySlice<Byte>, [Byte]>>.Error) {
                preferences = try IETF.RFC.`9110`.Field.Value.List(coder).parse(&input)
            } catch {
                preferences = []
            }
            return preferences.sorted { $0.quality > $1.quality }
        }
    }

    extension IETF.RFC.`9110`.Negotiation.EncodingPreference.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`9110`.Negotiation.EncodingPreference.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
