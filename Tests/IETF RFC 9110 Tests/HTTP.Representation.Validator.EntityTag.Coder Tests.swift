#if Coder
    import Byte
    import Foundation
    import IETF_RFC_9110
    import Testing

    @Suite
    struct `HTTP.Representation.Validator.EntityTag.Coder Tests` {

        @Test(.timeLimit(.minutes(1)))
        func `Parse strong ETag`() async throws {
            let parsed = HTTP.Representation.Validator.EntityTag.parse("\"abc123\"")

            #expect(parsed?.value == "abc123")
            #expect(parsed?.isWeak == false)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Parse weak ETag`() async throws {
            let parsed = HTTP.Representation.Validator.EntityTag.parse("W/\"abc123\"")

            #expect(parsed?.value == "abc123")
            #expect(parsed?.isWeak == true)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Parse invalid ETag`() async throws {
            #expect(HTTP.Representation.Validator.EntityTag.parse("invalid") == nil)
            #expect(HTTP.Representation.Validator.EntityTag.parse("") == nil)
            #expect(HTTP.Representation.Validator.EntityTag.parse("abc123") == nil)
        }

        @Test(arguments: ["\"a\\b\"", "\"a\\\""])
        func `a backslash is a character of the tag and escapes nothing`(_ text: String) throws {
            let tag = try #require(HTTP.Representation.Validator.EntityTag.parse(text))
            #expect(tag.headerValue == text)
            var bytes: [Byte] = []
            try HTTP.Representation.Validator.EntityTag.coder.serialize(tag, into: &bytes)
            #expect(bytes == [Byte](utf8: text))
        }

        @Test(arguments: ["\"a b\"", "\"a\"b", "\"a\" \"b\"", "\"a", "w/\"a\""])
        func `a space, what follows the closing quote and an open quote are refused`(_ text: String) {
            #expect(HTTP.Representation.Validator.EntityTag.parse(text) == nil)
        }

        @Test
        func `the ETag examples of RFC 9110 are read`() {
            #expect(HTTP.Representation.Validator.EntityTag.parse("\"xyzzy\"") == .strong("xyzzy"))
            #expect(HTTP.Representation.Validator.EntityTag.parse("W/\"xyzzy\"") == .weak("xyzzy"))
            #expect(HTTP.Representation.Validator.EntityTag.parse("\"\"") == .strong(""))
        }

        @Test(.timeLimit(.minutes(1)))
        func `Codable - strong`() async throws {
            let encoder = JSONEncoder()
            let decoder = JSONDecoder()

            let etag = HTTP.Representation.Validator.EntityTag.strong("abc123")
            let encoded = try encoder.encode(etag)
            let decoded = try decoder.decode(HTTP.Representation.Validator.EntityTag.self, from: encoded)

            #expect(decoded == etag)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Codable - weak`() async throws {
            let encoder = JSONEncoder()
            let decoder = JSONDecoder()

            let etag = HTTP.Representation.Validator.EntityTag.weak("abc123")
            let encoded = try encoder.encode(etag)
            let decoded = try decoder.decode(HTTP.Representation.Validator.EntityTag.self, from: encoded)

            #expect(decoded == etag)
        }

        @Test(.timeLimit(.minutes(1)))
        func `String literal`() async throws {
            let strong = try #require(HTTP.Representation.Validator.EntityTag("\"abc\""))
            #expect(strong.value == "abc")
            #expect(strong.isWeak == false)

            let weak = try #require(HTTP.Representation.Validator.EntityTag("W/\"abc\""))
            #expect(weak.value == "abc")
            #expect(weak.isWeak == true)
        }

    }
#endif
