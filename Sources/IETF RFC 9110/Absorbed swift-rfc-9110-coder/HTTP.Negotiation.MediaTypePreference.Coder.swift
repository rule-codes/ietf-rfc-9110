#if Coder
    public import Byte
    public import Coder
    public import Cursor
    public import IETF_RFC_6838
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.Negotiation.MediaTypePreference {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`9110`.Negotiation.MediaTypePreference.Coder {
        public typealias Output = IETF.RFC.`9110`.Negotiation.MediaTypePreference

        public typealias Failure = IETF.RFC.`9110`.Negotiation.MediaTypePreference.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            var range: IETF.RFC.`9110`.MediaRange
            do throws(IETF.RFC.`9110`.MediaRange.Error) {
                range = try IETF.RFC.`9110`.MediaRange.Coder<Input, Buffer>().parse(&input)
            } catch {
                throw .range(error)
            }

            var quality = IETF.RFC.`9110`.Negotiation.QualityValue.default
            if let index = range.parameters.firstIndex(where: { $0.name == .q }) {
                guard let parsed = IETF.RFC.`9110`.Negotiation.QualityValue.parse(range.parameters[index].value) else {
                    throw .weight(.invalidQValue)
                }
                quality = parsed
                range.parameters.removeSubrange(index...)
            }

            return Output(range: range, quality: quality)
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            do throws(IETF.RFC.`9110`.MediaRange.Error) {
                try IETF.RFC.`9110`.MediaRange.Coder<Input, Buffer>().serialize(output.range, into: &buffer)
            } catch {
                throw .range(error)
            }

            guard output.quality != .default else { return }
            buffer.append(contentsOf: ";q=".utf8.lazy.map(Byte.init(bitPattern:)))
            do throws(IETF.RFC.`9110`.Negotiation.QualityValue.Error) {
                try IETF.RFC.`9110`.Negotiation.QualityValue.Coder<Input, Buffer>()
                    .serialize(output.quality, into: &buffer)
            } catch {
                throw .weight(error)
            }
        }
    }

    extension IETF.RFC.`6838`.MediaType.Name {
        static let q = Self(__unchecked: (), rawValue: "q")
    }

    extension IETF.RFC.`9110`.Negotiation.MediaTypePreference {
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
                return lhs.range.specificity > rhs.range.specificity
            }
        }
    }
#endif
