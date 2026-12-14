import Byte
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Status.Reason Tests` {
    @Test
    func `a status of RFC 9110 has the reason phrase section 15 gives it`() {
        #expect(HTTP.Status.Reason(.ok) == HTTP.Status.Reason([Byte](utf8: "OK")))
        #expect(HTTP.Status.Reason(.notFound) == HTTP.Status.Reason([Byte](utf8: "Not Found")))
        #expect(HTTP.Status.Reason(HTTP.Status(413)) == HTTP.Status.Reason([Byte](utf8: "Content Too Large")))
    }

    @Test
    func `a status RFC 9110 does not define has no reason phrase`() {
        #expect(HTTP.Status.Reason(HTTP.Status(299)) == nil)
        #expect(HTTP.Status.Reason(HTTP.Status(429)) == nil)
    }
}
