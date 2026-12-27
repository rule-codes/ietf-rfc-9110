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

extension `HTTP.Referer Tests` {
    @Test(arguments: [
        ("http://user@example.org", "http://example.org"),
        ("//user@example.org/a@b", "//example.org/a@b"),
        ("http://example.org/a@b", "http://example.org/a@b"),
    ])
    func `only the userinfo of the authority goes`(_ text: String, _ kept: String) throws {
        #expect(HTTP.Referer(try IETF.RFC.`3986`.URI(text)).reference.value == kept)
    }
}
