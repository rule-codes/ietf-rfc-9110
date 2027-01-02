import IETF_RFC_5322
import IETF_RFC_9110
import Testing

@Suite struct `IETF.RFC.9110.Date Tests` {

    @Test(.tags(.`section 5.6.7`, .`rule HTTP-date`, .`rule IMF-fixdate`, .`rule date1`, .`rule asctime-date`, .`rule obs-date`))
    func `a date is read from each of the three forms and written in the preferred one`() throws {
        let now = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_798_000_000)
        for text in ["Sun, 06 Nov 1994 08:49:37 GMT", "Sunday, 06-Nov-94 08:49:37 GMT", "Sun Nov  6 08:49:37 1994"] {
            let date = try HTTP.Date(text, now: now)
            #expect(date.moment.secondsSinceEpoch == 784_111_777)
            #expect(date.description == "Sun, 06 Nov 1994 08:49:37 GMT")
        }
    }

    @Test(.tags(.`section 5.6.7`, .`rule rfc850-date`))
    func `a two-digit year is no date without the moment it is read at`() {
        #expect(throws: HTTP.Date.Error.text) { try HTTP.Date("Sunday, 06-Nov-94 08:49:37 GMT") }
        #expect(throws: HTTP.Date.Error.text) { try HTTP.Date("1994-11-06T08:49:37Z") }
    }

    @Test
    func `a moment is held in GMT, and two moments that are the same in different zones are one date`() throws {
        let local = try HTTP.Date(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777, timezoneOffsetSeconds: -5 * 3600))
        let other = try HTTP.Date("Sun, 06 Nov 1994 08:49:37 GMT")
        #expect(local == other)
        #expect(local.moment.timezoneOffsetSeconds == 0)
        #expect(try other < HTTP.Date("Sun, 06 Nov 1994 08:49:38 GMT"))
    }

    @Test(arguments: [Int64.min, -62_167_219_201, 253_402_300_800, .max])
    func `a moment whose year is not four digits is refused`(_ seconds: Int64) {
        #expect(throws: HTTP.Date.Error.year) { try HTTP.Date(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: seconds)) }
    }

    @Test
    func `the first and the last second that four digits can name are dates`() throws {
        #expect(try HTTP.Date(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: -62_167_219_200)).description == "Sat, 01 Jan 0000 00:00:00 GMT")
        #expect(try HTTP.Date(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 253_402_300_799)).description == "Fri, 31 Dec 9999 23:59:59 GMT")
    }
}
