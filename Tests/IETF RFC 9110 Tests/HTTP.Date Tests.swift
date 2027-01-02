import IETF_RFC_5322
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Date Tests` {
    static let now = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_798_000_000)

    @Test(
        .tags(
            .`section 5.6.7`,
            .`rule GMT`,
            .`rule HTTP-date`,
            .`rule IMF-fixdate`,
            .`rule day`,
            .`rule day-name`,
            .`rule hour`,
            .`rule minute`,
            .`rule month`,
            .`rule obs-date`,
            .`rule second`,
            .`rule time-of-day`,
            .`rule year`
        )
    )
    func `Header value format - IMF-fixdate`() async throws {
        let httpDate = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777)

        let field = HTTP.Field(dateTime: httpDate)

        let headerValue = field.value.text

        #expect(headerValue == "Sun, 06 Nov 1994 08:49:37 GMT")
        #expect(headerValue.contains("GMT"))
        #expect(!headerValue.contains("+0000"))
    }

    @Test(
        .tags(
            .`section 5.6.7`,
            .`rule GMT`,
            .`rule HTTP-date`,
            .`rule IMF-fixdate`,
            .`rule day`,
            .`rule day-name`,
            .`rule hour`,
            .`rule minute`,
            .`rule month`,
            .`rule obs-date`,
            .`rule second`,
            .`rule time-of-day`,
            .`rule year`
        )
    )
    func `Parse IMF-fixdate format`() async throws {
        let field = try HTTP.Field(name: "Date", value: "Sun, 06 Nov 1994 08:49:37 GMT")
        let parsed = field.dateTime(now: Self.now)

        #expect(parsed != nil)

        let expectedTimestamp: Int64 = 784_111_777
        let diff = abs(parsed!.secondsSinceEpoch - expectedTimestamp)
        #expect(diff < 1)
    }

    @Test(.tags(.`section 5.6.7`, .`rule HTTP-date`, .`rule date2`, .`rule day-name-l`, .`rule obs-date`, .`rule rfc850-date`))
    func `Parse RFC 850 format (obsolete)`() async throws {

        let field = try HTTP.Field(name: "Date", value: "Sunday, 06-Nov-94 08:49:37 GMT")
        let parsed = field.dateTime(now: Self.now)

        #expect(parsed != nil)

        let expectedTimestamp: Int64 = 784_111_777
        #expect(abs(parsed!.secondsSinceEpoch - expectedTimestamp) < 1)
    }

    @Test(.tags(.`section 5.6.7`, .`rule HTTP-date`, .`rule asctime-date`, .`rule date3`, .`rule obs-date`))
    func `Parse asctime format (obsolete)`() async throws {

        let field = try HTTP.Field(name: "Date", value: "Sun Nov  6 08:49:37 1994")
        let parsed = field.dateTime(now: Self.now)

        #expect(parsed != nil)

        let expectedTimestamp: Int64 = 784_111_777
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

    @Test(.tags(.`section 6.6.1`, .`section 8.8.2`, .`section 8.8.2.1`, .`rule Date`, .`rule Last-Modified`))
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

    @Test(
        .tags(.`section 5.6.7`, .`rule HTTP-date`, .`rule date2`, .`rule day-name-l`, .`rule obs-date`, .`rule rfc850-date`),
        arguments: [
            ("Monday, 24-Dec-76 12:00:00 GMT", 2076),
            ("Friday, 31-Dec-76 12:00:00 GMT", 1976),
            ("Saturday, 01-Jan-77 00:00:00 GMT", 1977),
            ("Saturday, 01-Jan-00 00:00:00 GMT", 2000),
            ("Thursday, 24-Dec-26 00:00:00 GMT", 2026),
        ]
    )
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

    @Test(.tags(.`rule GMT`, .`rule IMF-fixdate`, .`rule date1`, .`rule day`, .`rule day-name`, .`rule hour`, .`rule minute`, .`rule month`, .`rule second`, .`rule time-of-day`, .`rule year`))
    func `a leap second is the second after 59`() throws {
        let before = try #require(Self.read("Sat, 31 Dec 2016 23:59:59 GMT"))
        let leap = try #require(Self.read("Sat, 31 Dec 2016 23:59:60 GMT"))
        #expect(leap.secondsSinceEpoch == before.secondsSinceEpoch + 1)
        #expect(Self.read("Sat, 31 Dec 2016 23:59:61 GMT") == nil)
    }
}

extension `HTTP.Date Tests` {
    @Test(
        .tags(.`rule GMT`, .`rule IMF-fixdate`, .`rule date1`, .`rule day`, .`rule day-name`, .`rule hour`, .`rule minute`, .`rule month`, .`rule second`, .`rule time-of-day`, .`rule year`),
        arguments: [
            (0, "Thu, 01 Jan 1970 00:00:00 GMT"),
            (-1, "Wed, 31 Dec 1969 23:59:59 GMT"),
            (-62_135_596_800, "Mon, 01 Jan 0001 00:00:00 GMT"),
            (253_402_300_799, "Fri, 31 Dec 9999 23:59:59 GMT"),
        ]
    )
    func `a moment is written with two digits a part and four for the year`(_ seconds: Int64, _ text: String) {
        let moment = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: seconds)
        #expect(HTTP.Field.Value(dateTime: moment).text == text)
    }

    @Test(.tags(.`rule GMT`, .`rule IMF-fixdate`, .`rule day`, .`rule day-name`, .`rule hour`, .`rule minute`, .`rule month`, .`rule second`, .`rule time-of-day`, .`rule year`))
    func `a moment in another zone is written in GMT`() {
        let moment = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777, timezoneOffsetSeconds: -5 * 3600)
        #expect(HTTP.Field.Value(dateTime: moment).text == "Sun, 06 Nov 1994 08:49:37 GMT")
    }
}

extension `HTTP.Date Tests` {
    @Test(
        .tags(
            .`section 5.6.7`,
            .`rule GMT`,
            .`rule HTTP-date`,
            .`rule IMF-fixdate`,
            .`rule day`,
            .`rule day-name`,
            .`rule hour`,
            .`rule minute`,
            .`rule month`,
            .`rule obs-date`,
            .`rule second`,
            .`rule time-of-day`,
            .`rule year`
        ),
        arguments: [
            "Sun, 06 Nov 1994 08:49:37 UTC", "Sun, 06 Nov 94 08:49:37 GMT", "Sun, 06 Abc 1994 08:49:37 GMT", "Sun, 32 Jan 1994 08:49:37 GMT",
            "Sunday, 06-Nov-94 08:49:37 UTC", "Sunday, 06-Nov-1994 08:49:37 GMT", "Sunday, 06-Nov 08:49:37 GMT", "Sunday, 06-Nov-94 08:49:37",
            "Sun Nov 6 08:49:37 94", "Sun Nov 6 08:49:37", "Sun Nov 6 08:49:xx 1994", "Sun Nov 6 08:49 1994",
        ]
    )
    func `a date outside the three forms is not read`(_ text: String) {
        #expect(Self.read(text) == nil)
    }
}

extension `HTTP.Date Tests` {
    @Test(arguments: [Int64.min, Int64.max])
    func `a two-digit year read at a moment without a four-digit year is no date`(_ seconds: Int64) {
        let now = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: seconds)
        #expect(Self.read("Sunday, 06-Nov-94 08:49:37 GMT", now: now) == nil)
    }

    @Test(.tags(.`rule GMT`, .`rule IMF-fixdate`, .`rule day`, .`rule day-name`, .`rule hour`, .`rule minute`, .`rule month`, .`rule second`, .`rule time-of-day`, .`rule year`))
    func `a year is four digits, without a sign`() {
        #expect(Self.read("Sun, 06 Nov -994 08:49:37 GMT") == nil)
        #expect(Self.read("Sat, 01 Jan 0000 00:00:00 GMT")?.components.year == 0)
        #expect(Self.read("Fri, 31 Dec 9999 23:59:59 GMT")?.components.year == 9999)
    }
}

extension `HTTP.Date Tests` {
    @Test
    func `a leap second is written as the second after it, as it is read`() throws {
        let before = try #require(Self.read("Sat, 31 Dec 2016 23:59:59 GMT"))
        let leap = try IETF.RFC.`5322`.DateTime(leapSecondAfter: before)
        #expect(HTTP.Field.Value(dateTime: leap).text == "Sun, 01 Jan 2017 00:00:00 GMT")
    }
}

extension `HTTP.Date Tests` {
    @Test(.tags(.`section 8.8.2`, .`section 8.8.2.1`, .`rule Last-Modified`))
    func `Last-Modified is never written later than the Date`() {
        let date = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777)
        let later = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_778)
        let earlier = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_776)
        #expect(HTTP.Field.Value(lastModified: later, date: date).text == "Sun, 06 Nov 1994 08:49:37 GMT")
        #expect(HTTP.Field.Value(lastModified: earlier, date: date).text == "Sun, 06 Nov 1994 08:49:36 GMT")
    }
}
