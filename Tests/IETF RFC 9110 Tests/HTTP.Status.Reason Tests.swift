import Byte
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Status.Reason Tests` {
    @Test(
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
    @Test(arguments: [306, 418])
    func `a status that RFC 9110 reserves and leaves unused has no reason phrase`(_ code: Int) {
        #expect(HTTP.Status.Reason.phrase(HTTP.Status(code)) == nil)
        #expect(HTTP.Status.Reason(HTTP.Status(code)) == nil)
    }
}
