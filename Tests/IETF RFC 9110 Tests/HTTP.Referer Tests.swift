import IETF_RFC_3986
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Referer Tests` {
    @Test
    func `a Referer never carries a fragment or userinfo`() throws {
        let uri = try IETF.RFC.`3986`.URI("http://user:secret@www.example.org/hypertext/Overview.html#top")
        let referer = HTTP.Referer(uri)
        #expect(HTTP.Field.Value(referer: referer).text == "http://www.example.org/hypertext/Overview.html")
        #expect(HTTP.Referer(HTTP.Field.Value(unchecked: "/a#b")) == nil)
    }

    @Test
    func `a partial URI is relative to the target`() throws {
        let referer = try #require(HTTP.Referer(HTTP.Field.Value(unchecked: "../a")))
        let target = try IETF.RFC.`3986`.URI("http://example.org/b/c/d")
        #expect(try referer.resolved(against: target).value == "http://example.org/b/a")
    }
}
