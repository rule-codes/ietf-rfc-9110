#if Coder
    import Byte
    import IANA_Media_Types
    import IETF_RFC_9110
    import Parser
    import Serializer
    import Testing

    @Suite
    struct `HTTP.MediaType.Coder Tests` {

        @Test(.tags(.`section 8.3.1`, .`rule media-type`, .`rule subtype`, .`rule type`))
        func `A media type parses with its parameters`() throws {
            let mediaType = try HTTP.MediaType("text/html; charset=\"utf-8\"; level=1")
            #expect(mediaType.type == .text)
            #expect(mediaType.charset == "utf-8")
            #expect(mediaType.description == "text/html; charset=utf-8; level=1")
        }

        @Test
        func `A media range is no media type`() {
            #expect(throws: HTTP.MediaType.Error.self) { try HTTP.MediaType("text/*") }
            #expect(throws: HTTP.MediaType.Error.self) { try HTTP.MediaType("*/*") }
            #expect(throws: HTTP.MediaType.Error.self) { try HTTP.MediaType("text") }
        }

        @Test
        func `A media range parses its stars`() throws {
            #expect(HTTP.MediaRange.parse("*/*") == .any)
            #expect(HTTP.MediaRange.parse("text/*") == .init(type: .text))
            #expect(HTTP.MediaRange.parse("application/json") == .init(.json))
            #expect(HTTP.MediaRange.parse("*/json") == nil)
        }

        @Test
        func `A parsed media range contains the media types it describes`() throws {
            #expect(try #require(HTTP.MediaRange.parse("application/json")).contains(.json))
            #expect(try #require(HTTP.MediaRange.parse("application/*")).contains(.json))
            #expect(try #require(HTTP.MediaRange.parse("*/*")).contains(.json))
            #expect(try #require(HTTP.MediaRange.parse("text/*")).contains(.json) == false)
        }
    }
    extension `HTTP.MediaType.Coder Tests` {
        @Test(.tags(.`section 12.5.1`, .`rule Accept`, .`rule media-range`))
        func `a media range is read, refused when a wildcard type names a subtype, and written back`() throws {
            let any = try #require(HTTP.MediaRange.parse("*/*"))
            let html = try #require(HTTP.MediaRange.parse("text/html;level=1"))
            #expect(HTTP.MediaRange.parse("*/html") == nil)
            #expect(HTTP.MediaRange.parse("text") == nil)
            #expect(HTTP.MediaRange.parse("text/html;level") == nil)
            #expect(HTTP.MediaRange.parse("text/html;") == HTTP.MediaRange.parse("text/html"))
            #expect(HTTP.MediaRange.parse("text/html") != nil)
            for range in [any, html] {
                var buffer: [Byte] = []
                try HTTP.MediaRange.coder.serialize(range, into: &buffer)
                var input = buffer[...]
                #expect(try HTTP.MediaRange.coder.parse(&input) == range)
            }
        }
    }
#endif
