#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.Negotiation.LanguagePreference {
        public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`9110`.Negotiation.LanguagePreference.Coder {
        public typealias Failure = IETF.RFC.`9110`.Negotiation.Weighted<IETF.RFC.`9110`.Token.Coder<Input, Buffer>>.Error

        public var body:
            some Coding
                & Parsing<Input, IETF.RFC.`9110`.Negotiation.LanguagePreference, Failure>
                & Serializing<IETF.RFC.`9110`.Negotiation.LanguagePreference, Buffer, Failure>
        {
            return IETF.RFC.`9110`.Negotiation.Weighted(IETF.RFC.`9110`.Token.Coder<Input, Buffer>())
                .map(
                    to: { IETF.RFC.`9110`.Negotiation.LanguagePreference(language: .init(unchecked: $0.value.description), quality: $0.quality) },
                    from: { (value: IETF.RFC.`9110`.Token(unchecked: $0.language.value), quality: $0.quality) }
                )
        }
    }

    extension IETF.RFC.`9110`.Negotiation.LanguagePreference {
        public static func parse(_ headerValue: String) -> [Self] {
            var input = [Byte](utf8: headerValue)[...]
            let preferences: [Self]
            do throws(IETF.RFC.`9110`.Field.Value.List<Coder<ArraySlice<Byte>, [Byte]>>.Error) {
                preferences = try IETF.RFC.`9110`.Field.Value.List(coder).parse(&input)
            } catch {
                preferences = []
            }
            return preferences.sorted { lhs, rhs in
                if lhs.quality != rhs.quality {
                    return lhs.quality > rhs.quality
                }
                return lhs.language.value.count > rhs.language.value.count
            }
        }
    }
#endif

#if Coder
    extension IETF.RFC.`9110`.Negotiation.LanguagePreference {

        /// The offered language an `Accept-Language` field value prefers most, by the rules of `best(of:accepting:)` on parsed preferences.
        ///
        /// An empty field value, or one that does not parse, has no ranges, and every language is acceptable.
        public static func best(
            of offered: [IETF.RFC.`9110`.Representation.Language],
            accepting field: String
        ) -> IETF.RFC.`9110`.Representation.Language? {
            var input = [Byte](utf8: field)[...]
            let preferences: [Self]
            do {
                preferences = try IETF.RFC.`9110`.Field.Value.List(coder).parse(&input)
            } catch {
                preferences = []
            }
            return best(of: offered, accepting: preferences)
        }

        /// The offered language an `Accept-Language` field value prefers most, by the rules of `lookup(of:accepting:)` on parsed preferences.
        ///
        /// An empty field value, or one that does not parse, has no ranges, and every language is acceptable.
        public static func lookup(
            of offered: [IETF.RFC.`9110`.Representation.Language],
            accepting field: String
        ) -> IETF.RFC.`9110`.Representation.Language? {
            var input = [Byte](utf8: field)[...]
            let preferences: [Self]
            do {
                preferences = try IETF.RFC.`9110`.Field.Value.List(coder).parse(&input)
            } catch {
                preferences = []
            }
            return lookup(of: offered, accepting: preferences)
        }
    }
#endif
