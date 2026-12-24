import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Status Class Tests` {
    @Test(arguments: [(471, 400), (299, 200), (306, 300), (599, 500), (404, 404), (99, 500), (600, 500), (999, 500)])
    func `an unrecognized status is the x00 of its class`(_ code: Int, _ expected: Int) {
        #expect(HTTP.Status(code).equivalent() == HTTP.Status(expected))
    }

    @Test
    func `a status the caller recognizes stays`() {
        #expect(HTTP.Status(429).equivalent(recognizing: [429]) == 429)
        #expect(!HTTP.Status(600).isValid)
    }

    @Test
    func `the heuristically cacheable statuses are those of section 15.1`() {
        let cacheable = (100...599).filter { HTTP.Status($0).isHeuristicallyCacheable }
        #expect(cacheable == [200, 203, 204, 206, 300, 301, 308, 404, 405, 410, 414, 501])
    }
}
