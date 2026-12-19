#if Coder
    import IANA_Media_Types
    import IETF_RFC_9110
    import Testing

    @Suite
    struct `HTTP.MediaType.Coder Tests` {

        @Test
        func `A media type parses with its parameters`() throws {
            let mediaType = try #require(HTTP.MediaType.parse("text/html; charset=\"utf-8\"; level=1"))
            #expect(mediaType.type == .text)
            #expect(mediaType.charset == "utf-8")
            #expect(mediaType.description == "text/html; charset=utf-8; level=1")
        }

        @Test
        func `A media range is no media type`() {
            #expect(HTTP.MediaType.parse("text/*") == nil)
            #expect(HTTP.MediaType.parse("*/*") == nil)
            #expect(HTTP.MediaType.parse("text") == nil)
        }

        @Test
        func `A media range parses its stars`() throws {
            #expect(HTTP.MediaRange.parse("*/*") == .any)
            #expect(HTTP.MediaRange.parse("text/*") == .init(type: .text))
            #expect(HTTP.MediaRange.parse("application/json") == .init(.json))
            #expect(HTTP.MediaRange.parse("*/json") == nil)
        }

        @Test
        func `A media type matches a pattern`() {
            #expect(HTTP.MediaType.json.matches("application/json"))
            #expect(HTTP.MediaType.json.matches("application/*"))
            #expect(HTTP.MediaType.json.matches("*/*"))
            #expect(!HTTP.MediaType.json.matches("text/*"))
        }
    }
#endif
