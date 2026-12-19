import IETF_RFC_6838
import IETF_RFC_9110
import Testing

@Suite struct `IETF.RFC.9110.MediaType and IETF.RFC.6838.MediaType Tests` {

    @Test func `An RFC 6838 media type becomes the same HTTP media type`() throws {
        var standard = try IETF.RFC.`6838`.MediaType("text/html")
        standard.parameters = [.init(name: try .init("charset"), value: "utf-8")]
        let http = IETF.RFC.`9110`.MediaType(standard)
        #expect(http.value == "text/html; charset=utf-8")
    }

    @Test func `An HTTP media type becomes the same RFC 6838 media type`() {
        let standard = IETF.RFC.`6838`.MediaType(IETF.RFC.`9110`.MediaType.svg.utf8)
        #expect(standard?.description == "image/svg+xml; charset=utf-8")
    }

    @Test func `A media range is no RFC 6838 media type`() {
        #expect(IETF.RFC.`6838`.MediaType(IETF.RFC.`9110`.MediaType("*", "*")) == nil)
    }
}
