import Byte
import IETF_RFC_9110_Additional_Status_Codes
import Testing

enum `IETF.RFC.6585 Tests` {}

extension `IETF.RFC.6585 Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `IETF.RFC.6585 Tests` {
    typealias Status = IETF.RFC.`9110`.Status

    static func phrase(_ reason: Status.Reason?) -> String? {
        reason.map { String(decoding: $0.bytes.map(\.bitPattern), as: UTF8.self) }
    }
}

extension `IETF.RFC.6585 Tests`.Test.Unit {

    @Test(arguments: [
        (`IETF.RFC.6585 Tests`.Status.preconditionRequired, 428, "Precondition Required"),
        (.tooManyRequests, 429, "Too Many Requests"),
        (.requestHeaderFieldsTooLarge, 431, "Request Header Fields Too Large"),
        (.networkAuthenticationRequired, 511, "Network Authentication Required"),
    ])
    func `each status has its code and reason phrase`(
        status: `IETF.RFC.6585 Tests`.Status,
        code: Int,
        phrase: String
    ) {
        #expect(status.code == code)
        #expect(status == `IETF.RFC.6585 Tests`.Status(code))
        #expect(`IETF.RFC.6585 Tests`.phrase(IETF.RFC.`6585`.reason(for: status)) == phrase)
    }

    @Test
    func `428, 429 and 431 are client errors, 511 is a server error`() {
        #expect(`IETF.RFC.6585 Tests`.Status.preconditionRequired.isClientError)
        #expect(`IETF.RFC.6585 Tests`.Status.tooManyRequests.isClientError)
        #expect(`IETF.RFC.6585 Tests`.Status.requestHeaderFieldsTooLarge.isClientError)
        #expect(`IETF.RFC.6585 Tests`.Status.networkAuthenticationRequired.isServerError)
        #expect(!`IETF.RFC.6585 Tests`.Status.networkAuthenticationRequired.isClientError)
    }

    @Test
    func `the document defines exactly four statuses, in code order`() {
        #expect(IETF.RFC.`6585`.statuses.map(\.code) == [428, 429, 431, 511])
    }

    @Test
    func `only 429 may carry Retry-After`() {
        #expect(IETF.RFC.`6585`.permitsRetryAfter(.tooManyRequests))
        #expect(!IETF.RFC.`6585`.permitsRetryAfter(.preconditionRequired))
        #expect(!IETF.RFC.`6585`.permitsRetryAfter(.requestHeaderFieldsTooLarge))
        #expect(!IETF.RFC.`6585`.permitsRetryAfter(.networkAuthenticationRequired))
    }

    @Test
    func `a cache must not store any of the four`() {
        for status in IETF.RFC.`6585`.statuses {
            #expect(IETF.RFC.`6585`.forbidsStorage(of: status))
        }
    }
}

extension `IETF.RFC.6585 Tests`.Test.`Edge Case` {

    @Test(arguments: [200, 404, 412, 413, 430, 503])
    func `a status outside the document has no phrase and no rule here`(code: Int) {
        let status = `IETF.RFC.6585 Tests`.Status(code)
        #expect(IETF.RFC.`6585`.reason(for: status) == nil)
        #expect(!IETF.RFC.`6585`.permitsRetryAfter(status))
        #expect(!IETF.RFC.`6585`.forbidsStorage(of: status))
    }
}
