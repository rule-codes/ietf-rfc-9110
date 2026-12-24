import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Trailer Tests` {
    @Test
    func `Trailer lists field names`() throws {
        let trailer = try #require(HTTP.Trailer(HTTP.Field.Value(unchecked: "Expires, , etag")))
        #expect(trailer.names == [.expires, .etag])
        #expect(HTTP.Field.Value(trailer: trailer).text == "Expires, etag")
    }
}
