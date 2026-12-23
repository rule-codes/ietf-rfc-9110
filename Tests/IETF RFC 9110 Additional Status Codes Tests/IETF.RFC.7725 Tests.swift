import Byte
import IETF_RFC_9110_Additional_Status_Codes
import Testing

@Suite
struct `IETF.RFC.7725 Tests` {
    @Test
    func `451 has its code, class and reason phrase`() throws {
        let status = IETF.RFC.`9110`.Status.unavailableForLegalReasons
        #expect(status.code == 451)
        #expect(status.isClientError)
        let reason = try #require(IETF.RFC.`7725`.reason(for: status))
        #expect(reason == .unavailableForLegalReasons)
        #expect(String(decoding: reason.bytes, as: UTF8.self) == "Unavailable For Legal Reasons")
    }

    @Test
    func `the document defines one status and has no phrase for another`() {
        #expect(IETF.RFC.`7725`.statuses.map(\.code) == [451])
        #expect(IETF.RFC.`7725`.reason(for: .ok) == nil)
    }
}
