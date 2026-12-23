import Byte
import IETF_RFC_9110_Additional_Status_Codes
import Testing

@Suite
struct `IETF.RFC.8470 Tests` {
    @Test
    func `425 has its code, class and reason phrase`() throws {
        let status = IETF.RFC.`9110`.Status.tooEarly
        #expect(status.code == 425)
        #expect(status.isClientError)
        let reason = try #require(IETF.RFC.`8470`.reason(for: status))
        #expect(reason == .tooEarly)
        #expect(String(decoding: reason.bytes, as: UTF8.self) == "Too Early")
    }

    @Test
    func `the document defines one status and has no phrase for another`() {
        #expect(IETF.RFC.`8470`.statuses.map(\.code) == [425])
        #expect(IETF.RFC.`8470`.reason(for: .ok) == nil)
    }
}
