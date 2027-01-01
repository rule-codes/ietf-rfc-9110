import Checkpoint
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Message.Response Tests` {
    @Test(.tags(.`section 3.4`, .`section 6`, .`section 6.2`, .`section 6.4`))
    func `Response retains semantic control and content`() throws {
        let response = HTTP.Message.Response<String>(
            status: .ok,
            content: "hello"
        )

        #expect(response.status == .ok)
        #expect(response.content == "hello")
    }

    @Test
    func `A response seeks back to its checkpoint`() {
        var response = HTTP.Message.Response<String>(status: .ok, content: "hello")
        let checkpoint = response.checkpoint
        response.status = .notFound
        response.content = nil
        response.seek(to: checkpoint)

        #expect(response == HTTP.Message.Response<String>(status: .ok, content: "hello"))
    }
}
