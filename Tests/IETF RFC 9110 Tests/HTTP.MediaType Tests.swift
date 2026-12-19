import IANA_Media_Types
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.MediaType Tests` {

    @Test
    func `An HTTP media type is the RFC 6838 media type`() throws {
        let mediaType: HTTP.MediaType = try IETF.RFC.`6838`.MediaType("text/html")
        #expect(mediaType == .html)
    }

    @Test
    func `utf8 states charset utf-8`() {
        #expect(HTTP.MediaType.plain.utf8.description == "text/plain; charset=utf-8")
        #expect(HTTP.MediaType.plain.utf8.charset == "utf-8")
    }

    @Test
    func `with charset replaces a charset and keeps other parameters`() throws {
        let mediaType = try HTTP.MediaType("text/plain; Charset=latin1; format=flowed")
        #expect(mediaType.with(charset: "utf-8").description == "text/plain; format=flowed; charset=utf-8")
    }

    @Test
    func `A media type matches the ranges that contain it`() throws {
        #expect(HTTP.MediaType.json.matches(.any))
        #expect(HTTP.MediaType.json.matches(.init(type: .application)))
        #expect(!HTTP.MediaType.json.matches(.init(type: .text)))
        #expect(HTTP.MediaType.json.utf8.matches(.init(.json)))
        #expect(!HTTP.MediaType.json.matches(.init(.xmlApp)))
    }

    @Test
    func `A media range is written with stars for what it leaves open`() {
        #expect(HTTP.MediaRange.any.description == "*/*")
        #expect(HTTP.MediaRange(type: .image).description == "image/*")
        #expect(HTTP.MediaRange(.svg).description == "image/svg+xml")
    }
}
