import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.TE Tests` {
    @Test(.tags(.`section 10.1.4`, .`rule TE`, .`rule t-codings`, .`rule transfer-coding`, .`rule transfer-parameter`))
    func `trailers, transfer parameters and weights are read and written`() throws {
        let text = "trailers, deflate;q=0.5, gzip;level=9;q=1.000"
        let te = try #require(HTTP.TE(HTTP.Field.Value(unchecked: text)))
        #expect(te.acceptsTrailers)
        #expect(te.codings.map(\.name.rawValue) == ["deflate", "gzip"])
        #expect(te.codings.map(\.weight.thousandths) == [500, 1000])
        #expect(HTTP.Field.Value(te: te).text == "trailers, deflate;q=0.5, gzip;level=9")
    }

    @Test(.tags(.`section 10.1.4`, .`rule TE`, .`rule t-codings`, .`rule transfer-coding`, .`rule transfer-parameter`), arguments: ["gzip;q=2", "gzip;q=0.1234", "gzip;q=1;a=b", "trailers;q=0.5"])
    func `a weight outside the grammar is refused`(_ text: String) {
        #expect(HTTP.TE(HTTP.Field.Value(unchecked: text)) == nil)
    }
}

extension `HTTP.TE Tests` {
    @Test
    func `every weight a TE field can hold is read as it is written`() throws {
        for thousandths in 0...1000 {
            let weight = try #require(HTTP.Negotiation.QualityValue(thousandths))
            let te = HTTP.TE(HTTP.Field.Value(unchecked: "gzip;q=\(weight)"))
            #expect(te?.codings.first?.weight == weight)
        }
    }
}

extension `HTTP.TE Tests` {
    @Test(
        .tags(.`section 10.1.4`, .`rule TE`, .`rule t-codings`, .`rule transfer-coding`, .`rule transfer-parameter`),
        arguments: ["@", "gzip;level", "gzip;q=", "gzip;q=10", "gzip;q=0.5.5", "gzip;q=x", "gzip;q=0.x"]
    )
    func `a coding outside the grammar is refused`(_ text: String) {
        #expect(HTTP.TE(HTTP.Field.Value(unchecked: text)) == nil)
    }

    @Test
    func `a TE without trailers names its codings alone`() throws {
        let te = HTTP.TE(codings: [.init(name: try HTTP.Token("gzip"))])
        #expect(HTTP.Field.Value(te: te).text == "gzip")
    }
}

extension `HTTP.TE Tests` {
    @Test(.tags(.`section 10.1.4`, .`rule TE`, .`rule t-codings`, .`rule transfer-coding`, .`rule transfer-parameter`))
    func `white space may stand around each part, and a semicolon without a parameter is passed over`() throws {
        let te = try #require(HTTP.TE(HTTP.Field.Value(unchecked: " gzip ; level = 9 ;; q\t=\t0.5 , br ")))
        #expect(te.codings.map(\.description) == ["gzip;level=9;q=0.5", "br"])
    }
}
