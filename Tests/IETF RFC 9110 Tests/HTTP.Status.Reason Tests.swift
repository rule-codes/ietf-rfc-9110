import Byte
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Status.Reason Tests` {
    @Test(
        .tags(
            .`section 15.1`,
            .`section 15.2.1`,
            .`section 15.2.2`,
            .`section 15.3.1`,
            .`section 15.3.2`,
            .`section 15.3.3`,
            .`section 15.3.4`,
            .`section 15.3.5`,
            .`section 15.3.6`,
            .`section 15.3.7`,
            .`section 15.4.1`,
            .`section 15.4.2`,
            .`section 15.4.3`,
            .`section 15.4.4`,
            .`section 15.4.5`,
            .`section 15.4.6`,
            .`section 15.4.8`,
            .`section 15.4.9`,
            .`section 15.5.1`,
            .`section 15.5.2`,
            .`section 15.5.3`,
            .`section 15.5.4`,
            .`section 15.5.5`,
            .`section 15.5.6`,
            .`section 15.5.7`,
            .`section 15.5.8`,
            .`section 15.5.9`,
            .`section 15.5.10`,
            .`section 15.5.11`,
            .`section 15.5.12`,
            .`section 15.5.13`,
            .`section 15.5.14`,
            .`section 15.5.15`,
            .`section 15.5.16`,
            .`section 15.5.17`,
            .`section 15.5.18`,
            .`section 15.5.20`,
            .`section 15.5.21`,
            .`section 15.5.22`,
            .`section 15.6.1`,
            .`section 15.6.2`,
            .`section 15.6.3`,
            .`section 15.6.4`,
            .`section 15.6.5`,
            .`section 15.6.6`
        ),
        arguments: [
            (100, "Continue"),
            (101, "Switching Protocols"),
            (200, "OK"),
            (201, "Created"),
            (202, "Accepted"),
            (203, "Non-Authoritative Information"),
            (204, "No Content"),
            (205, "Reset Content"),
            (206, "Partial Content"),
            (300, "Multiple Choices"),
            (301, "Moved Permanently"),
            (302, "Found"),
            (303, "See Other"),
            (304, "Not Modified"),
            (305, "Use Proxy"),
            (307, "Temporary Redirect"),
            (308, "Permanent Redirect"),
            (400, "Bad Request"),
            (401, "Unauthorized"),
            (402, "Payment Required"),
            (403, "Forbidden"),
            (404, "Not Found"),
            (405, "Method Not Allowed"),
            (406, "Not Acceptable"),
            (407, "Proxy Authentication Required"),
            (408, "Request Timeout"),
            (409, "Conflict"),
            (410, "Gone"),
            (411, "Length Required"),
            (412, "Precondition Failed"),
            (413, "Content Too Large"),
            (414, "URI Too Long"),
            (415, "Unsupported Media Type"),
            (416, "Range Not Satisfiable"),
            (417, "Expectation Failed"),
            (421, "Misdirected Request"),
            (422, "Unprocessable Content"),
            (426, "Upgrade Required"),
            (500, "Internal Server Error"),
            (501, "Not Implemented"),
            (502, "Bad Gateway"),
            (503, "Service Unavailable"),
            (504, "Gateway Timeout"),
            (505, "HTTP Version Not Supported"),
        ]
    )
    func `a status of RFC 9110 has the reason phrase section 15 gives it`(_ code: Int, _ phrase: String) {
        #expect(HTTP.Status.Reason(HTTP.Status(code)) == HTTP.Status.Reason([Byte](utf8: phrase)))
    }

    @Test
    func `the phrase as text holds the bytes of the reason`() {
        for code in 100...599 {
            let status = HTTP.Status(code)
            let phrase = HTTP.Status.Reason.phrase(status)
            #expect(phrase.map { HTTP.Status.Reason([Byte](utf8: $0)) } == HTTP.Status.Reason(status))
        }
    }

    @Test
    func `a status RFC 9110 does not define has no reason phrase`() {
        #expect(HTTP.Status.Reason(HTTP.Status(299)) == nil)
        #expect(HTTP.Status.Reason(HTTP.Status(429)) == nil)
    }
}

extension `HTTP.Status.Reason Tests` {
    @Test(.tags(.`section 15.4.7`, .`section 15.5.19`), arguments: [306, 418])
    func `a status that RFC 9110 reserves and leaves unused has no reason phrase`(_ code: Int) {
        #expect(HTTP.Status.Reason.phrase(HTTP.Status(code)) == nil)
        #expect(HTTP.Status.Reason(HTTP.Status(code)) == nil)
    }
}
