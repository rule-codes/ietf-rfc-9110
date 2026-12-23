import Byte
import IETF_RFC_9110_Additional_Status_Codes
import Testing

@Suite
struct `IETF.RFC.8297 Tests` {
    @Test
    func `103 has its code, class and reason phrase`() throws {
        let status = IETF.RFC.`9110`.Status.earlyHints
        #expect(status.code == 103)
        #expect(status.isInformational)
        let reason = try #require(IETF.RFC.`8297`.reason(for: status))
        #expect(reason == .earlyHints)
        #expect(String(decoding: reason.bytes, as: UTF8.self) == "Early Hints")
    }

    @Test
    func `the document defines one status and has no phrase for another`() {
        #expect(IETF.RFC.`8297`.statuses.map(\.code) == [103])
        #expect(IETF.RFC.`8297`.reason(for: .ok) == nil)
    }
}
