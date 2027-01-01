#if Coder
    import IANA_Media_Types
    import Byte
    import Coder
    import Cursor
    import Parser
    @testable import IETF_RFC_9110
    import Serializer
    import Testing

    private struct Stalled: Cursor.`Protocol` {

        struct Checkpoint: Equatable {
            let position: Int

            static func == (_: Self, _: Self) -> Bool { true }
        }

        typealias Element = Byte

        typealias Failure = Never

        let bytes: [Byte]

        var position = 0

        init(_ text: String) {
            bytes = text.utf8.map(Byte.init(bitPattern:))
        }

        var checkpoint: Checkpoint { .init(position: position) }

        mutating func seek(to checkpoint: Checkpoint) {
            position = checkpoint.position
        }

        mutating func next() -> Byte? {
            guard position < bytes.count else { return nil }
            defer { position += 1 }
            return bytes[position]
        }
    }

    @Suite
    struct `Coder Tests` {

        @Test(.tags(.`section 5.6.6`, .`section 8.3.1`, .`rule media-type`, .`rule parameter`, .`rule parameter-name`, .`rule parameter-value`, .`rule parameters`, .`rule subtype`, .`rule type`))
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

        @Test(.tags(.`rule ETag`, .`rule entity-tag`, .`rule opaque-tag`, .`rule weak`))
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
                parameters: try .init(["realm": "example", "scope": "read write"])
            )
            var bytes: [Byte] = []
            try HTTP.Authentication.Challenge.coder.serialize(challenge, into: &bytes)
            #expect(bytes == "Bearer realm=\"example\", scope=\"read write\"".utf8.map(Byte.init(bitPattern:)))

            var input = bytes[...]
            #expect(try HTTP.Authentication.Challenge.coder.parse(&input) == challenge)
        }

        @Test(.tags(.`section 11.4`, .`section 11.6.2`, .`section 11.7.2`, .`rule Authorization`, .`rule Proxy-Authorization`, .`rule credentials`))
        func `Credentials round-trip`() throws {
            let credentials = try HTTP.Authentication.Credentials.bearer("token123")
            var bytes: [Byte] = []
            try HTTP.Authentication.Credentials.coder.serialize(credentials, into: &bytes)
            #expect(bytes == "Bearer token123".utf8.map(Byte.init(bitPattern:)))

            var input = bytes[...]
            #expect(try HTTP.Authentication.Credentials.coder.parse(&input) == credentials)
        }

        @Test
        func `Preconditions parse entity tag lists and wildcards`() throws {
            let list = HTTP.Precondition.parseIfMatch("\"a\", W/\"b\"")
            #expect(list == .ifMatch(.listed([.strong("a"), .weak("b")])))

            #expect(HTTP.Precondition.parseIfNoneMatch(" * ") == .ifNoneMatch(.any))
            #expect(HTTP.Precondition.parseIfMatch("nonsense") == nil)
        }

        @Test
        func `A media range refuses a parameter that the cursor reports no progress for`() {
            var input = Stalled("text/html;level=1")
            #expect(throws: HTTP.MediaRange.Error.invalidParameter(.expectedName(.empty))) {
                _ = try HTTP.MediaRange.Coder<Stalled, [Byte]>().parse(&input)
            }
        }

        @Test
        func `A list refuses a cursor that seems not to move, and goes back to the element before`() {
            var input = Stalled("a,b")
            #expect(throws: HTTP.Field.Value.List<HTTP.Token.Coder<Stalled, [Byte]>>.Error.delimiter) {
                _ = try HTTP.Field.Value.List(HTTP.Token.Coder<Stalled, [Byte]>()).parse(&input)
            }
            #expect(input.position == 1)
        }

        @Test
        func `A challenge is read from a cursor whose checkpoints compare equal`() throws {
            var input = Stalled("Basic ")
            #expect(try HTTP.Authentication.Challenge.Coder<Stalled, [Byte]>().parse(&input) == .init(scheme: .basic))
        }
    }
    extension `Coder Tests` {
        @Test
        func `lists of tokens and directives skip empty elements and give nothing for a malformed list`() {
            #expect(HTTP.Field.Value.tokens(in: "a, , b") == ["a", "b"])
            #expect(HTTP.Field.Value.tokens(in: "@").isEmpty)
            #expect(HTTP.Field.Value.tokens(in: "a, @") == ["a"])
            #expect(HTTP.Field.Value.directives(in: "no-cache, max-age=5").map(\.name) == ["no-cache", "max-age"])
            #expect(HTTP.Field.Value.directives(in: "@").isEmpty)
        }

        @Test
        func `a directive writes a token value bare and any other quoted`() throws {
            let list = HTTP.Field.Value.List(HTTP.Field.Value.Directive.Coder<ArraySlice<Byte>, [Byte]>())
            var buffer: [Byte] = []
            try list.serialize([(name: "a", value: nil), (name: "b", value: "1"), (name: "c", value: "d e")], into: &buffer)
            #expect(String(decoding: buffer.map(\.bitPattern), as: UTF8.self) == "a, b=1, c=\"d e\"")
        }

        @Test(.tags(.`section 5.6.3`, .`rule OWS`, .`rule RWS`))
        func `required white space is read and written as its canonical bytes`() throws {
            let coder = HTTP.RWS.Coder<ArraySlice<Byte>, [Byte]>()
            var input = [Byte](utf8: " \t x")[...]
            try coder.parse(&input)
            #expect(Array(input) == [Byte](utf8: "x"))
            #expect(throws: HTTP.RWS.Error.expectedWhitespace) { try coder.parse(&input) }
            var buffer: [Byte] = []
            try coder.serialize((), into: &buffer)
            #expect(buffer == [Byte](utf8: " "))
        }

        @Test
        func `a quoted string may escape a byte above ASCII and a parameter needs its equals sign`() throws {
            var input = [Byte](utf8: "\"\\é\"")[...]
            #expect(try HTTP.QuotedString.coder.parse(&input) == "é")
            var parameter = [Byte](utf8: "name value")[...]
            #expect(throws: HTTP.Parameter.Error.self) { try HTTP.Parameter.coder.parse(&parameter) }
        }
    }

    extension `Coder Tests` {
        @Test
        func `a list refuses an element that gives back its delimiter`() {
            let whole = [Byte](utf8: "a,b")[...]
            let list = HTTP.Field.Value.List(Rewind(rest: whole.dropFirst()))
            var input = whole
            #expect(throws: (any Swift.Error).self) { try list.parse(&input) }
        }
    }

    private struct Rewind: Coding {
        typealias Input = ArraySlice<Byte>
        typealias Buffer = [Byte]
        typealias Output = Void
        typealias Failure = Never

        let rest: ArraySlice<Byte>

        borrowing func parse(_ input: inout ArraySlice<Byte>) { input = rest }

        borrowing func serialize(_ output: Void, into buffer: inout [Byte]) {}
    }
#endif
