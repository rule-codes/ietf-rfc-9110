#if Coder
    import IANA_Media_Types
    import Byte
    import Coder
    import Cursor
    import Parser
    import IETF_RFC_9110
    import Serializer
    import Testing

    @Suite
    struct `Coder Tests` {

        @Test
        func `A media type with parameters round-trips as a range`() throws {
            let mediaType = try HTTP.MediaType("text/html; charset=utf-8")
            let range = HTTP.MediaRange(mediaType)
            var bytes: [Byte] = []
            try HTTP.MediaRange.coder.serialize(range, into: &bytes)
            #expect(bytes == "text/html; charset=utf-8".utf8.map(Byte.init(bitPattern:)))

            var input = bytes[...]
            let decoded = try HTTP.MediaRange.coder.parse(&input)
            #expect(decoded == range)
            #expect(decoded.parameters == mediaType.parameters)
            #expect(input.isEmpty)
        }

        @Test
        func `A media type is written as the range coder writes it`() throws {
            let mediaType = try HTTP.MediaType("multipart/form-data; boundary=\"a b; c\"; charset=utf-8")
            let range = HTTP.MediaRange(mediaType)
            var bytes: [Byte] = []
            try HTTP.MediaRange.coder.serialize(range, into: &bytes)
            #expect(bytes == mediaType.description.utf8.map(Byte.init(bitPattern:)))
            #expect(HTTP.MediaRange.parse(mediaType.description)?.parameters == mediaType.parameters)
        }

        @Test
        func `An entity tag round-trips in both strengths`() throws {
            for tag in [HTTP.Representation.Validator.EntityTag.strong("abc"), HTTP.Representation.Validator.EntityTag.weak("abc")] {
                var bytes: [Byte] = []
                try HTTP.Representation.Validator.EntityTag.coder.serialize(tag, into: &bytes)
                #expect(bytes == tag.headerValue.utf8.map(Byte.init(bitPattern:)))

                var input = bytes[...]
                #expect(try HTTP.Representation.Validator.EntityTag.coder.parse(&input) == tag)
            }
        }

        @Test
        func `A quality value round-trips through its canonical spelling`() throws {
            for thousandths in [0, 1, 100, 500, 999, 1000] {
                let quality = try #require(HTTP.Negotiation.QualityValue(thousandths))
                var bytes: [Byte] = []
                try HTTP.Negotiation.QualityValue.coder.serialize(quality, into: &bytes)

                var input = bytes[...]
                #expect(try HTTP.Negotiation.QualityValue.coder.parse(&input) == quality)
                #expect(input.isEmpty)
            }
        }

        @Test
        func `A media type preference serializes its weight only when it is not the default`() throws {
            let plain = HTTP.Negotiation.MediaTypePreference(range: .init(.json))
            var bytes: [Byte] = []
            try HTTP.Negotiation.MediaTypePreference.coder.serialize(plain, into: &bytes)
            #expect(bytes == "application/json".utf8.map(Byte.init(bitPattern:)))

            let weighted = HTTP.Negotiation.MediaTypePreference(
                range: .init(.json),
                quality: try #require(HTTP.Negotiation.QualityValue(900))
            )
            bytes = []
            try HTTP.Negotiation.MediaTypePreference.coder.serialize(weighted, into: &bytes)
            #expect(bytes == "application/json;q=0.9".utf8.map(Byte.init(bitPattern:)))

            var input = bytes[...]
            let decoded = try HTTP.Negotiation.MediaTypePreference.coder.parse(&input)
            #expect(decoded == weighted)
        }

        @Test
        func `A charset preference is a weighted token`() throws {
            var input = [Byte](utf8: "utf-8;q=0.5")[...]
            let preference = try HTTP.Negotiation.CharsetPreference.coder.parse(&input)
            #expect(preference.charset == "utf-8")
            #expect(preference.quality.thousandths == 500)

            var bytes: [Byte] = []
            try HTTP.Negotiation.CharsetPreference.coder.serialize(preference, into: &bytes)
            #expect(bytes == "utf-8;q=0.5".utf8.map(Byte.init(bitPattern:)))
        }

        @Test
        func `A challenge round-trips its parameters`() throws {
            let challenge = HTTP.Authentication.Challenge(
                scheme: .bearer,
                parameters: ["realm": "example", "scope": "read write"]
            )
            var bytes: [Byte] = []
            try HTTP.Authentication.Challenge.coder.serialize(challenge, into: &bytes)
            #expect(bytes == "Bearer realm=example, scope=\"read write\"".utf8.map(Byte.init(bitPattern:)))

            var input = bytes[...]
            #expect(try HTTP.Authentication.Challenge.coder.parse(&input) == challenge)
        }

        @Test
        func `Credentials round-trip`() throws {
            let credentials = HTTP.Authentication.Credentials.bearer("token123")
            var bytes: [Byte] = []
            try HTTP.Authentication.Credentials.coder.serialize(credentials, into: &bytes)
            #expect(bytes == "Bearer token123".utf8.map(Byte.init(bitPattern:)))

            var input = bytes[...]
            #expect(try HTTP.Authentication.Credentials.coder.parse(&input) == credentials)
        }

        @Test
        func `Preconditions parse entity tag lists and wildcards`() throws {
            let list = HTTP.Precondition.parseIfMatch("\"a\", W/\"b\"")
            #expect(list == .ifMatch([.strong("a"), .weak("b")]))

            #expect(HTTP.Precondition.parseIfNoneMatch(" * ") == .ifNoneMatch([HTTP.Precondition.wildcardTag]))
            #expect(HTTP.Precondition.parseIfMatch("nonsense") == nil)
        }
    }
#endif
