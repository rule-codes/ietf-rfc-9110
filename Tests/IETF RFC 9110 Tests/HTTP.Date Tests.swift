import IETF_RFC_5322
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Date Tests` {
    static let now = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_798_000_000)

    @Test
    func `Header value format - IMF-fixdate`() async throws {
        let httpDate = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777)

        let field = HTTP.Field(dateTime: httpDate)

        let headerValue = field.value.text

        #expect(headerValue == "Sun, 06 Nov 1994 08:49:37 GMT")
        #expect(headerValue.contains("GMT"))
        #expect(!headerValue.contains("+0000"))
    }

    @Test
    func `Parse IMF-fixdate format`() async throws {
        let field = try HTTP.Field(name: "Date", value: "Sun, 06 Nov 1994 08:49:37 GMT")
        let parsed = field.dateTime(now: Self.now)

        #expect(parsed != nil)

        let expectedTimestamp = 784_111_777
        let diff = abs(parsed!.secondsSinceEpoch - expectedTimestamp)
        #expect(diff < 1)
    }

    @Test
    func `Parse RFC 850 format (obsolete)`() async throws {

        let field = try HTTP.Field(name: "Date", value: "Sunday, 06-Nov-94 08:49:37 GMT")
        let parsed = field.dateTime(now: Self.now)

        #expect(parsed != nil)

        let expectedTimestamp = 784_111_777
        #expect(abs(parsed!.secondsSinceEpoch - expectedTimestamp) < 1)
    }

    @Test
    func `Parse asctime format (obsolete)`() async throws {

        let field = try HTTP.Field(name: "Date", value: "Sun Nov  6 08:49:37 1994")
        let parsed = field.dateTime(now: Self.now)

        #expect(parsed != nil)

        let expectedTimestamp = 784_111_777
        #expect(abs(parsed!.secondsSinceEpoch - expectedTimestamp) < 1)
    }

    @Test
    func `Parse invalid date`() async throws {
        #expect(try HTTP.Field(name: "Date", value: "invalid").dateTime(now: Self.now) == nil)
        #expect(try HTTP.Field(name: "Date", value: "").dateTime(now: Self.now) == nil)
        #expect(
            try HTTP.Field(name: "Date", value: "2024-11-16").dateTime(now: Self.now) == nil
        )
    }

    @Test
    func `Round trip - format and parse`() async throws {
        let original = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777)

        let field = HTTP.Field(dateTime: original)
        let parsed = field.dateTime(now: Self.now)

        #expect(parsed != nil)
        let diff = abs(parsed!.secondsSinceEpoch - original.secondsSinceEpoch)
        #expect(diff < 1)
    }

    static func read(_ text: String, now: IETF.RFC.`5322`.DateTime = Self.now) -> IETF.RFC.`5322`.DateTime? {
        HTTP.Field.Value(unchecked: text).dateTime(now: now)
    }

    @Test(arguments: [
        ("Monday, 24-Dec-76 12:00:00 GMT", 2076),
        ("Friday, 31-Dec-76 12:00:00 GMT", 1976),
        ("Saturday, 01-Jan-77 00:00:00 GMT", 1977),
        ("Saturday, 01-Jan-00 00:00:00 GMT", 2000),
        ("Thursday, 24-Dec-26 00:00:00 GMT", 2026),
    ])
    func `a two-digit year more than 50 years ahead is the most recent past year with those digits`(_ text: String, year: Int) throws {
        let now = try #require(Self.read("Thu, 24 Dec 2026 12:00:00 GMT"))
        #expect(Self.read(text, now: now)?.components.year == year)
    }

    @Test
    func `the reference moment given decides the century`() {
        let early = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 0)
        #expect(Self.read("Friday, 06-Nov-19 08:49:37 GMT", now: early)?.components.year == 2019)
        #expect(Self.read("Friday, 06-Nov-20 08:49:37 GMT", now: early)?.components.year == 1920)
    }

    @Test
    func `a leap second is the second after 59`() throws {
        let before = try #require(Self.read("Sat, 31 Dec 2016 23:59:59 GMT"))
        let leap = try #require(Self.read("Sat, 31 Dec 2016 23:59:60 GMT"))
        #expect(leap.secondsSinceEpoch == before.secondsSinceEpoch + 1)
        #expect(Self.read("Sat, 31 Dec 2016 23:59:61 GMT") == nil)
    }
}
