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

    @Test(arguments: ["\u{0}", "\r", "\n"], ["", "a"])
    func `A field value refuses NUL, CR and LF`(forbidden: String, around: String) {
        #expect(throws: HTTP.Field.Error.self) { try HTTP.Field.Value(around + forbidden + around) }
    }

    @Test
    func `A content type field is written from a media type`() throws {
        let field = try HTTP.Field(contentType: HTTP.MediaType.json.utf8)
        #expect(field.name == .contentType)
        #expect(field.value.text == "application/json; charset=utf-8")
    }
}

extension `HTTP.Field Tests` {
    @Test(
        arguments: [
            (.cacheControl, "Cache-Control"),
            (.expect, "Expect"),
            (.host, "Host"),
            (.maxForwards, "Max-Forwards"),
            (.pragma, "Pragma"),
            (.range, "Range"),
            (.te, "TE"),
            (.from, "From"),
            (.referer, "Referer"),
            (.userAgent, "User-Agent"),
            (.accept, "Accept"),
            (.acceptCharset, "Accept-Charset"),
            (.acceptEncoding, "Accept-Encoding"),
            (.acceptLanguage, "Accept-Language"),
            (.authorization, "Authorization"),
            (.proxyAuthorization, "Proxy-Authorization"),
            (.wwwAuthenticate, "WWW-Authenticate"),
            (.proxyAuthenticate, "Proxy-Authenticate"),
            (.age, "Age"),
            (.expires, "Expires"),
            (.date, "Date"),
            (.location, "Location"),
            (.retryAfter, "Retry-After"),
            (.vary, "Vary"),
            (.server, "Server"),
            (.contentType, "Content-Type"),
            (.contentEncoding, "Content-Encoding"),
            (.contentLanguage, "Content-Language"),
            (.contentLocation, "Content-Location"),
            (.contentLength, "Content-Length"),
            (.contentRange, "Content-Range"),
            (.trailer, "Trailer"),
            (.transferEncoding, "Transfer-Encoding"),
            (.etag, "ETag"),
            (.lastModified, "Last-Modified"),
            (.ifMatch, "If-Match"),
            (.ifNoneMatch, "If-None-Match"),
            (.ifModifiedSince, "If-Modified-Since"),
            (.ifUnmodifiedSince, "If-Unmodified-Since"),
            (.ifRange, "If-Range"),
            (.connection, "Connection"),
            (.close, "close"),
            (.keepAlive, "Keep-Alive"),
            (.upgrade, "Upgrade"),
            (.allow, "Allow"),
            (.cookie, "Cookie"),
            (.setCookie, "Set-Cookie"),
            (.origin, "Origin"),
            (.strictTransportSecurity, "Strict-Transport-Security"),
        ] as [(HTTP.Field.Name, String)]
    )
    func `each registered field name is spelled as the registry spells it`(_ name: HTTP.Field.Name, _ spelling: String) {
        #expect(name.rawValue == spelling)
        #expect(name.description == spelling)
    }

    @Test
    func `a field is written as its name, a colon and its value`() throws {
        #expect(try HTTP.Field(name: "Server", value: "one").description == "Server: one")
    }
}
