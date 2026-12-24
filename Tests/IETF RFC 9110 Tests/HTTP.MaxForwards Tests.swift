import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.MaxForwards Tests` {
    @Test
    func `Max-Forwards is counted down and stops at zero`() throws {
        let two = try #require(HTTP.MaxForwards(HTTP.Field.Value(unchecked: "2")))
        #expect(two.forwarded()?.remaining == 1)
        #expect(two.forwarded()?.forwarded()?.remaining == 0)
        #expect(two.forwarded()?.forwarded()?.forwarded() == nil)
        #expect(HTTP.Field.Value(maxForwards: two).text == "2")
    }

    @Test
    func `the recipient's maximum bounds the forwarded value`() throws {
        let large = try #require(HTTP.MaxForwards(HTTP.Field.Value(unchecked: String(repeating: "9", count: 40))))
        #expect(large.forwarded(supporting: 10)?.remaining == 10)
        #expect(HTTP.MaxForwards(HTTP.Field.Value(unchecked: "-1")) == nil)
    }
}
