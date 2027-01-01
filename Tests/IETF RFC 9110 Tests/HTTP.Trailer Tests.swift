import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Trailer Tests` {
    @Test(.tags(.`section 6.6.2`, .`rule Trailer`))
    func `Trailer lists field names`() throws {
        let trailer = try #require(HTTP.Trailer(HTTP.Field.Value(unchecked: "Expires, , etag")))
        #expect(trailer.names == [.expires, .etag])
        #expect(HTTP.Field.Value(trailer: trailer).text == "Expires, etag")
    }
}

extension `HTTP.Trailer Tests` {
    @Test(.tags(.`section 6.6.2`, .`rule Trailer`), arguments: ["Expires, @", "Expires ETag"])
    func `a list with what is no field name is refused`(_ text: String) {
        #expect(HTTP.Trailer(HTTP.Field.Value(unchecked: text)) == nil)
    }
}
