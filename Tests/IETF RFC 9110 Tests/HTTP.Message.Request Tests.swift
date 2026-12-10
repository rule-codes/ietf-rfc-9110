import Checkpoint
import IETF_RFC_3986
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Message.Request Tests` {
    @Test
    func `Request retains semantic control and content`() throws {
        let uri = try IETF.RFC.`3986`.URI("https://example.com/greeting?name=Blob")
        let request = HTTP.Message.Request<String>(
            method: .get,
            target: .resource(uri),
            content: "hello"
        )

        #expect(request.method == .get)
        #expect(request.target == .resource(uri))
        #expect(request.content == "hello")
    }

    @Test
    func `A request seeks back to its checkpoint`() {
        var request = HTTP.Message.Request<String>(method: .post, target: .asterisk, content: "hello")
        let checkpoint = request.checkpoint
        request.method = .get
        request.content = nil
        request.seek(to: checkpoint)

        #expect(request == HTTP.Message.Request<String>(method: .post, target: .asterisk, content: "hello"))
    }
}
