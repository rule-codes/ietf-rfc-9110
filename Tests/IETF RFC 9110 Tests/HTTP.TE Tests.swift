import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.TE Tests` {
    @Test
    func `trailers, transfer parameters and weights are read and written`() throws {
        let text = "trailers, deflate;q=0.5, gzip;level=9;q=1.000"
        let te = try #require(HTTP.TE(HTTP.Field.Value(unchecked: text)))
        #expect(te.acceptsTrailers)
        #expect(te.codings.map(\.name.rawValue) == ["deflate", "gzip"])
        #expect(te.codings.map(\.weight.thousandths) == [500, 1000])
        #expect(HTTP.Field.Value(te: te).text == "trailers, deflate;q=0.5, gzip;level=9")
    }

    @Test(arguments: ["gzip;q=2", "gzip;q=0.1234", "gzip;q=1;a=b", "trailers;q=0.5"])
    func `a weight outside the grammar is refused`(_ text: String) {
        #expect(HTTP.TE(HTTP.Field.Value(unchecked: text)) == nil)
    }
}
