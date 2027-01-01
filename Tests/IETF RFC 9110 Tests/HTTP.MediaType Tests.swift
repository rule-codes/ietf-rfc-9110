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

    @Test(.tags(.`section 8.3.1`, .`rule media-type`, .`rule subtype`, .`rule type`))
    func `A media range contains the media types it describes`() throws {
        #expect(HTTP.MediaRange.any.contains(.json))
        #expect(HTTP.MediaRange(type: .application).contains(.json))
        #expect(!HTTP.MediaRange(type: .text).contains(.json))
        #expect(HTTP.MediaRange(.json).contains(.json.utf8))
        #expect(!HTTP.MediaRange(.xmlApp).contains(.json))
    }

    @Test
    func `A media range is written with stars for what it leaves open`() {
        #expect(HTTP.MediaRange.any.description == "*/*")
        #expect(HTTP.MediaRange(type: .image).description == "image/*")
        #expect(HTTP.MediaRange(.svg).description == "image/svg+xml")
    }
}
