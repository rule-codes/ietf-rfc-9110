import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.MaxForwards Tests` {
    @Test(.tags(.`section 7.6.2`, .`section 9.3.7`, .`section 9.3.8`, .`rule Max-Forwards`))
    func `Max-Forwards is counted down and stops at zero`() throws {
        let two = try #require(HTTP.MaxForwards(HTTP.Field.Value(unchecked: "2")))
        #expect(two.forwarded()?.remaining == 1)
        #expect(two.forwarded()?.forwarded()?.remaining == 0)
        #expect(two.forwarded()?.forwarded()?.forwarded() == nil)
        #expect(HTTP.Field.Value(maxForwards: two).text == "2")
    }

    @Test(.tags(.`section 2.3`, .`section 7.6.2`, .`rule Max-Forwards`))
    func `the recipient's maximum bounds the forwarded value`() throws {
        let large = try #require(HTTP.MaxForwards(HTTP.Field.Value(unchecked: String(repeating: "9", count: 40))))
        #expect(large.forwarded(supporting: 10)?.remaining == 10)
        #expect(HTTP.MaxForwards(HTTP.Field.Value(unchecked: "-1")) == nil)
    }
}
