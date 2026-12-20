#if Coder
    import IETF_RFC_9110
    import Testing

    @Suite
    struct `HTTP.Negotiation.Vary.Coder Tests` {

        @Test(.timeLimit(.minutes(1)))
        func `Parse field names`() async throws {
            let parsed = HTTP.Negotiation.Vary.parse("Accept-Encoding, User-Agent")

            #expect(parsed != nil)
            #expect(parsed?.fieldNames == ["accept-encoding", "user-agent"])
            #expect(parsed?.variesOnAllAspects == false)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Parse all aspects`() async throws {
            let parsed = HTTP.Negotiation.Vary.parse("*")

            #expect(parsed != nil)
            #expect(parsed?.variesOnAllAspects == true)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Parse with whitespace`() async throws {
            let parsed = HTTP.Negotiation.Vary.parse("  Accept-Encoding ,  User-Agent  ")

            #expect(parsed != nil)
            #expect(parsed?.fieldNames == ["accept-encoding", "user-agent"])
        }

        @Test(.timeLimit(.minutes(1)))
        func `Parse empty string`() async throws {
            #expect(HTTP.Negotiation.Vary.parse("") == nil)
            #expect(HTTP.Negotiation.Vary.parse("  ") == nil)
        }

        @Test(.timeLimit(.minutes(1)))
        func `LosslessStringConvertible`() async throws {
            let vary = HTTP.Negotiation.Vary("Accept-Encoding, User-Agent")

            #expect(vary != nil)
            #expect(vary?.fieldNames == ["accept-encoding", "user-agent"])
        }

        @Test(.timeLimit(.minutes(1)))
        func `Round trip - format and parse`() async throws {
            let original = HTTP.Negotiation.Vary(fieldNames: ["Accept-Encoding", "User-Agent"])
            let headerValue = original.headerValue
            let parsed = HTTP.Negotiation.Vary.parse(headerValue)

            #expect(parsed != nil)
            #expect(parsed == original)
        }
    }
#endif
