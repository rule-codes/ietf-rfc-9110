#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_5322
    import IETF_RFC_9110
    import Testing

    private enum Input {
        // WHY: built once and never mutated, so the counted calls only read it.
        nonisolated(unsafe) static let text: String = "a"
        // WHY: built once and never mutated, so the counted calls only read it.
        nonisolated(unsafe) static let now = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777)
        // WHY: built once and never mutated, so the counted calls only read it.
        nonisolated(unsafe) static let value = IETF.RFC.`9110`.Field.Value(unchecked: text)
        // WHY: built once and never mutated, so the counted calls only read it.
        nonisolated(unsafe) static let mediaTypes: [IETF.RFC.`9110`.MediaType] = [
            .init(type: .init(__unchecked: (), rawValue: "text"), subtype: .init(__unchecked: (), rawValue: "plain"))
        ]
        // WHY: built once and never mutated, so the counted calls only read it.
        nonisolated(unsafe) static let languages: [IETF.RFC.`9110`.Representation.Language] = [.english]
    }

    extension Allocations {
        @Test
        func `Field.Value.dateTime(now:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Field.Value.dateTime(now:)", expected: 2) { Benchmark.consume(Input.value.dateTime(now: Input.now)) }
        }

        @Test
        func `Authentication.Challenge.parse(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Authentication.Challenge.parse(_:)", expected: 2) { Benchmark.consume(IETF.RFC.`9110`.Authentication.Challenge.parse(Input.text)) }
        }

        @Test
        func `Authentication.Credentials.parse(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Authentication.Credentials.parse(_:)", expected: 2) { Benchmark.consume(IETF.RFC.`9110`.Authentication.Credentials.parse(Input.text)) }
        }

        @Test
        func `Field.Value.directives(in:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Field.Value.directives(in:)", expected: 5) { Benchmark.consume(IETF.RFC.`9110`.Field.Value.directives(in: Input.text)) }
        }

        @Test
        func `Field.Value.tokens(in:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Field.Value.tokens(in:)", expected: 6) { Benchmark.consume(IETF.RFC.`9110`.Field.Value.tokens(in: Input.text)) }
        }

        @Test
        func `MediaType.init(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.MediaType.init(_:)", expected: 5) {
                do throws(IETF.RFC.`9110`.MediaType.Error) {
                    Benchmark.consume(try IETF.RFC.`9110`.MediaType(Input.text))
                } catch {
                }
            }
        }

        @Test
        func `MediaRange.parse(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.MediaRange.parse(_:)", expected: 5) { Benchmark.consume(IETF.RFC.`9110`.MediaRange.parse(Input.text)) }
        }

        @Test
        func `Negotiation.CharsetPreference.parse(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Negotiation.CharsetPreference.parse(_:)", expected: 8) { Benchmark.consume(IETF.RFC.`9110`.Negotiation.CharsetPreference.parse(Input.text)) }
        }

        @Test
        func `Negotiation.EncodingPreference.parse(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Negotiation.EncodingPreference.parse(_:)", expected: 8) { Benchmark.consume(IETF.RFC.`9110`.Negotiation.EncodingPreference.parse(Input.text)) }
        }

        @Test
        func `Negotiation.LanguagePreference.best(of:accepting:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Negotiation.LanguagePreference.best(of: [IETF.RFC.`9110`.Representation.Language], accepting: String)", expected: 7) {
                Benchmark.consume(IETF.RFC.`9110`.Negotiation.LanguagePreference.best(of: Input.languages, accepting: Input.text))
            }
        }

        @Test
        func `Negotiation.LanguagePreference.lookup(of:accepting:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Negotiation.LanguagePreference.lookup(of: [IETF.RFC.`9110`.Representation.Language], accepting: String)", expected: 7) {
                Benchmark.consume(IETF.RFC.`9110`.Negotiation.LanguagePreference.lookup(of: Input.languages, accepting: Input.text))
            }
        }

        @Test
        func `Negotiation.LanguagePreference.parse(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Negotiation.LanguagePreference.parse(_:)", expected: 8) { Benchmark.consume(IETF.RFC.`9110`.Negotiation.LanguagePreference.parse(Input.text)) }
        }

        @Test
        func `Negotiation.MediaTypePreference.parse(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Negotiation.MediaTypePreference.parse(_:)", expected: 20) { Benchmark.consume(IETF.RFC.`9110`.Negotiation.MediaTypePreference.parse(Input.text)) }
        }

        @Test
        func `Negotiation.QualityValue.parse(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Negotiation.QualityValue.parse(_:)", expected: 1) { Benchmark.consume(IETF.RFC.`9110`.Negotiation.QualityValue.parse(Input.text)) }
        }

        @Test
        func `Negotiation.Vary.init(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Negotiation.Vary.init(_:)", expected: 7) { Benchmark.consume(IETF.RFC.`9110`.Negotiation.Vary(Input.text)) }
        }

        @Test
        func `Negotiation.Vary.parse(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Negotiation.Vary.parse(_:)", expected: 7) { Benchmark.consume(IETF.RFC.`9110`.Negotiation.Vary.parse(Input.text)) }
        }

        @Test
        func `Negotiation.selectMediaType(from:acceptHeader:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Negotiation.selectMediaType(from:acceptHeader:)", expected: 20) {
                Benchmark.consume(IETF.RFC.`9110`.Negotiation.selectMediaType(from: Input.mediaTypes, acceptHeader: Input.text))
            }
        }

        @Test
        func `Negotiation.selectMediaTypes(from:acceptHeader:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Negotiation.selectMediaTypes(from:acceptHeader:)", expected: 20) {
                Benchmark.consume(IETF.RFC.`9110`.Negotiation.selectMediaTypes(from: Input.mediaTypes, acceptHeader: Input.text))
            }
        }

        @Test
        func `Precondition.parseIfMatch(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Precondition.parseIfMatch(_:)", expected: 18) { Benchmark.consume(IETF.RFC.`9110`.Precondition.parseIfMatch(Input.text)) }
        }

        @Test
        func `Precondition.parseIfModifiedSince(_:now:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Precondition.parseIfModifiedSince(_:now:)", expected: 2) { Benchmark.consume(IETF.RFC.`9110`.Precondition.parseIfModifiedSince(Input.text, now: Input.now)) }
        }

        @Test
        func `Precondition.parseIfNoneMatch(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Precondition.parseIfNoneMatch(_:)", expected: 18) { Benchmark.consume(IETF.RFC.`9110`.Precondition.parseIfNoneMatch(Input.text)) }
        }

        @Test
        func `Precondition.parseIfRange(_:now:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Precondition.parseIfRange(_:now:)", expected: 7) { Benchmark.consume(IETF.RFC.`9110`.Precondition.parseIfRange(Input.text, now: Input.now)) }
        }

        @Test
        func `Precondition.parseIfUnmodifiedSince(_:now:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Precondition.parseIfUnmodifiedSince(_:now:)", expected: 2) {
                Benchmark.consume(IETF.RFC.`9110`.Precondition.parseIfUnmodifiedSince(Input.text, now: Input.now))
            }
        }

        @Test
        func `Representation.Encoding.parse(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Representation.Encoding.parse(_:)", expected: 7) { Benchmark.consume(IETF.RFC.`9110`.Representation.Encoding.parse(Input.text)) }
        }

        @Test
        func `Representation.Language.parse(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Representation.Language.parse(_:)", expected: 7) { Benchmark.consume(IETF.RFC.`9110`.Representation.Language.parse(Input.text)) }
        }

        @Test
        func `Representation.Validator.EntityTag.init(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Representation.Validator.EntityTag.init(_:)", expected: 5) { Benchmark.consume(IETF.RFC.`9110`.Representation.Validator.EntityTag(Input.text)) }
        }

        @Test
        func `Representation.Validator.EntityTag.parse(_:) of a one-character input`() {
            Self.record("IETF.RFC.`9110`.Representation.Validator.EntityTag.parse(_:)", expected: 5) { Benchmark.consume(IETF.RFC.`9110`.Representation.Validator.EntityTag.parse(Input.text)) }
        }
    }
#endif
