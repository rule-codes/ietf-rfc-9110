import Cardinal
import IETF_RFC_5322
import IETF_RFC_9110
import Testing

@Suite struct `HTTP.Retry Tests` {
    static let example = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777)

    static func read(_ text: String) -> IETF.RFC.`9110`.Retry? {
        IETF.RFC.`9110`.Retry(IETF.RFC.`9110`.Field.Value(unchecked: text), now: example)
    }

    @Test(.tags(.`section 10.2.3`, .`rule Retry-After`, .`rule delay-seconds`)) func `a number of seconds is read, between spaces and tabs, and written back`() {
        #expect(Self.read("120") == .delay(120))
        #expect(Self.read(" \t0 \t") == .delay(0))
        #expect(IETF.RFC.`9110`.Field.Value(retry: .delay(120)).text == "120")
        #expect(Self.read(IETF.RFC.`9110`.Field.Value(retry: .delay(.max)).text) == .delay(.max))
    }

    @Test(.tags(.`section 10.2.3`, .`rule Retry-After`, .`rule delay-seconds`)) func `each of the three date forms is read, and IMF-fixdate is written`() {
        for text in ["Sun, 06 Nov 1994 08:49:37 GMT", "Sunday, 06-Nov-94 08:49:37 GMT", "Sun Nov  6 08:49:37 1994"] {
            #expect(Self.read(text) == .date(Self.example))
        }
        #expect(IETF.RFC.`9110`.Field.Value(retry: .date(Self.example)).text == "Sun, 06 Nov 1994 08:49:37 GMT")
    }

    @Test(arguments: ["-5", "+5", "1.5", "5s", "", "soon", "Sun, 06 Nov 1994 08:49 GMT", "Sunday, 06-Nov-94 08:49 GMT", "Sun Nov  6 08:49 1994"])
    func `a sign, a fraction, other characters and a time without seconds are unreadable`(_ text: String) {
        #expect(Self.read(text) == nil)
    }

    @Test func `a number too large for the value is the largest value, and its wait is the longest one`() {
        let value = Self.read("999999999999999999999999999999")
        #expect(value == .delay(.max))
        #expect(value?.wait(from: Self.example) == .seconds(Int64.max))
    }

    @Test(.tags(.`section 10.2.3`, .`rule Retry-After`, .`rule delay-seconds`)) func `the wait of a date is counted from the moment given, and is zero when the date is not after it`() {
        let epoch = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 0)
        #expect(Self.read("Fri, 31 Dec 9999 23:59:59 GMT")?.wait(from: epoch) == .seconds(253_402_300_799))
        #expect(IETF.RFC.`9110`.Retry.date(epoch).wait(from: Self.example) == .zero)
        #expect(IETF.RFC.`9110`.Retry.date(Self.example).wait(from: Self.example) == .zero)
    }

    @Test(.tags(.`section 6.6.1`, .`rule Date`)) func `a response states the moment of a date by its Date field`() {
        let asked = IETF.RFC.`9110`.Field(name: .retryAfter, value: .init(unchecked: "Sun, 06 Nov 1994 08:50:37 GMT"))
        let sent = IETF.RFC.`9110`.Field(dateTime: Self.example)
        #expect(IETF.RFC.`9110`.Retry.wait(in: [asked, sent]) == .seconds(60))
        #expect(IETF.RFC.`9110`.Retry.wait(in: [asked]) == nil)
        #expect(IETF.RFC.`9110`.Retry.wait(in: [IETF.RFC.`9110`.Field(name: .retryAfter, value: .init(unchecked: "7"))]) == .seconds(7))
        #expect(IETF.RFC.`9110`.Retry.wait(in: [sent]) == nil)
    }
}

extension `HTTP.Retry Tests` {
    @Test func `a wait beyond what seconds can count is the longest one, and none backwards`() {
        let last = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: .max)
        let first = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: .min)
        #expect(IETF.RFC.`9110`.Retry.date(last).wait(from: first) == .seconds(Int64.max))
        #expect(IETF.RFC.`9110`.Retry.date(first).wait(from: last) == .zero)
    }
}

extension `HTTP.Retry Tests` {
    @Test func `a two-digit year without a moment to read it at is no wait`() {
        let asked = IETF.RFC.`9110`.Field(name: .retryAfter, value: .init(unchecked: "Sunday, 06-Nov-94 08:49:37 GMT"))
        #expect(IETF.RFC.`9110`.Retry.wait(in: [asked]) == nil)
        #expect(IETF.RFC.`9110`.Retry.wait(in: [asked], now: Self.example) == nil)
    }
}
