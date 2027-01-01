import IETF_RFC_3986
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Content.Location Tests` {
    @Test(.tags(.`section 4.1`, .`section 8.7`, .`rule Content-Location`, .`rule partial-URI`))
    func `Content-Location is read, resolved and written`() throws {
        let location = try #require(HTTP.Content.Location(HTTP.Field.Value(unchecked: "receipt/1")))
        let target = try IETF.RFC.`3986`.URI("http://example.org/shop/buy")
        #expect(try location.resolved(against: target).value == "http://example.org/shop/receipt/1")
        #expect(HTTP.Field.Value(contentLocation: location).text == "receipt/1")
        #expect(HTTP.Content.Location(HTTP.Field.Value(unchecked: "/a#b")) == nil)
    }
}

extension `HTTP.Content.Location Tests` {
    @Test(.tags(.`section 8.7`, .`rule Content-Location`), arguments: ["a b", "%zz"])
    func `text that is no URI reference is refused`(_ text: String) {
        #expect(HTTP.Content.Location(HTTP.Field.Value(unchecked: text)) == nil)
    }
}

extension `HTTP.Content.Location Tests` {
    @Test(.tags(.`section 4.2.4`, .`section 4.2.5`, .`rule partial-URI`), arguments: ["/a#b", "http://user@example.org/a", "https:///a"])
    func `a reference with a fragment, user information or no host is refused`(_ text: String) {
        #expect(HTTP.Content.Location(HTTP.Field.Value(unchecked: text)) == nil)
    }
}
