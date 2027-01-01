import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Allow Tests` {
    @Test(.tags(.`section 10.2.1`, .`rule Allow`))
    func `the example of section 10.2.1 is read and written`() throws {
        let allow = try #require(HTTP.Allow(HTTP.Field.Value(unchecked: "GET, HEAD, PUT")))
        #expect(allow.methods == [.get, .head, .put])
        #expect(HTTP.Field.Value(allow: allow).text == "GET, HEAD, PUT")
    }

    @Test(.tags(.`section 10.2.1`, .`rule Allow`))
    func `an empty Allow allows no method`() throws {
        let allow = try #require(HTTP.Allow(HTTP.Field.Value(unchecked: "")))
        #expect(allow.methods.isEmpty)
        #expect(HTTP.Field.Value(allow: allow).text.isEmpty)
    }
}

extension `HTTP.Allow Tests` {
    @Test(.tags(.`section 10.2.1`, .`rule Allow`), arguments: ["GET, @", "GET HEAD"])
    func `a list with what is no method is refused`(_ text: String) {
        #expect(HTTP.Allow(HTTP.Field.Value(unchecked: text)) == nil)
    }
}
