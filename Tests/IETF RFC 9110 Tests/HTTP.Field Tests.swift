import IANA_Media_Types
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Field Tests` {
    @Test
    func `Names compare without case`() throws {
        #expect(try HTTP.Field.Name("Content-Type") == HTTP.Field.Name("content-type"))
    }

    @Test
    func `A name another specification registers is made unchecked, as it is spelled`() {
        #expect(HTTP.Field.Name(unchecked: "Set-Cookie").rawValue == "Set-Cookie")
        #expect(HTTP.Field.Name(unchecked: "Set-Cookie") == HTTP.Field.Name(unchecked: "set-cookie"))
    }

    @Test
    func `A field retains its name and value`() throws {
        let field = try HTTP.Field(name: "Content-Type", value: "text/plain")
        #expect(field.name == .contentType)
        #expect(field.value.description == "text/plain")
    }

    @Test
    func `Headers preserve field line order`() throws {
        let first = try HTTP.Field(name: "X-A", value: "1")
        let second = try HTTP.Field(name: "X-B", value: "2")
        let third = try HTTP.Field(name: "X-A", value: "3")
        let headers: HTTP.Message.Headers = [first, second, third]

        #expect(Array(headers) == [first, second, third])
        #expect(headers[try .init("X-A")].map(\.description) == ["1", "3"])
    }

    @Test
    func `Trailers remain distinct from headers`() throws {
        let field = try HTTP.Field(name: "Digest", value: "value")
        let trailers: HTTP.Message.Trailers = [field]
        #expect(Array(trailers) == [field])
    }

    @Test
    func `A field value gives its text as it was given`() throws {
        let value = try HTTP.Field.Value(" https://example.com ")
        #expect(value.text == " https://example.com ")
        #expect(value.text == value.description)
    }

    @Test
    func `A field value gives its text as UTF-8 code units`() throws {
        let value = try HTTP.Field.Value("caf\u{E9}")
        #expect(Array(value.utf8) == [0x63, 0x61, 0x66, 0xC3, 0xA9])
    }

    @Test
    func `An unchecked field value gives its text unchanged`() {
        let value = HTTP.Field.Value(unchecked: "a\r\nb")
        #expect(value.text == "a\r\nb")
        #expect(value.utf8.count == 4)
    }

    @Test
    func `A content type field is written from a media type`() throws {
        let field = try HTTP.Field(contentType: HTTP.MediaType.json.utf8)
        #expect(field.name == .contentType)
        #expect(field.value.text == "application/json; charset=utf-8")
    }
}
