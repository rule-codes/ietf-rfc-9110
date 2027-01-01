#if Coder
    import IETF_RFC_9110
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite
    struct `HTTP.Negotiation.Vary.Coder Tests` {

        @Test(.tags(.`section 12.5.5`, .`rule Vary`), .hang)
        func `Parse field names`() async throws {
            let parsed = HTTP.Negotiation.Vary.parse("Accept-Encoding, User-Agent")

            #expect(parsed != nil)
            #expect(parsed?.fieldNames == ["accept-encoding", "user-agent"])
            #expect(parsed?.variesOnAllAspects == false)
        }

        @Test(.hang)
        func `Parse all aspects`() async throws {
            let parsed = HTTP.Negotiation.Vary.parse("*")

            #expect(parsed != nil)
            #expect(parsed?.variesOnAllAspects == true)
        }

        @Test(.hang)
        func `Parse with whitespace`() async throws {
            let parsed = HTTP.Negotiation.Vary.parse("  Accept-Encoding ,  User-Agent  ")

            #expect(parsed != nil)
            #expect(parsed?.fieldNames == ["accept-encoding", "user-agent"])
        }

        @Test(.hang)
        func `Parse empty string`() async throws {
            #expect(HTTP.Negotiation.Vary.parse("") == nil)
            #expect(HTTP.Negotiation.Vary.parse("  ") == nil)
        }

        @Test(.hang)
        func `LosslessStringConvertible`() async throws {
            let vary = HTTP.Negotiation.Vary("Accept-Encoding, User-Agent")

            #expect(vary != nil)
            #expect(vary?.fieldNames == ["accept-encoding", "user-agent"])
        }

        @Test(.hang)
        func `Round trip - format and parse`() async throws {
            let original = HTTP.Negotiation.Vary(fieldNames: ["Accept-Encoding", "User-Agent"])
            let headerValue = original.headerValue
            let parsed = HTTP.Negotiation.Vary.parse(headerValue)

            #expect(parsed != nil)
            #expect(parsed == original)
        }
    }
#endif
