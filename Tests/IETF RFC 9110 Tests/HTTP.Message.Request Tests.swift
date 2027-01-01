import Checkpoint
import IETF_RFC_3986
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Message.Request Tests` {
    @Test(.tags(.`section 3.4`, .`section 6`, .`section 6.2`, .`section 6.4`))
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

extension `HTTP.Message.Request Tests` {
    @Test(.tags(.`section 6.3`, .`section 6.5`, .`section 6.5.2`))
    func `headers and trailers append, find and remove fields by name`() throws {
        let one = try HTTP.Field(name: "Server", value: "one")
        let two = try HTTP.Field(name: "Vary", value: "two")

        var headers = HTTP.Message.Headers()
        #expect(headers.isEmpty)
        headers.append(one)
        headers.append(two)
        #expect(!headers.isEmpty)
        #expect(headers.values(.server) == [one.value])
        headers.remove(.server)
        #expect(Array(headers) == [two])

        var trailers = HTTP.Message.Trailers()
        #expect(trailers.isEmpty)
        trailers.append(one)
        trailers.append(two)
        #expect(!trailers.isEmpty)
        #expect(trailers[.vary] == [two.value])
        #expect(trailers.values(.server) == [one.value])
        trailers.remove(.vary)
        #expect(Array(trailers) == [one])
    }

    @Test(.tags(.`section 2.5`))
    func `a version has single digit parts and is ordered by major then minor`() throws {
        let one = try HTTP.Version(major: 1, minor: 1)
        #expect(try one < HTTP.Version(major: 2, minor: 0))
        #expect(try HTTP.Version(major: 1, minor: 0) < one)
        #expect(throws: HTTP.Version.Error.self) { try HTTP.Version(major: 10, minor: 0) }
        #expect(throws: HTTP.Version.Error.self) { try HTTP.Version(major: 1, minor: 10) }
    }

    @Test(.tags(.`section 2.5`))
    func `a version of two digits is the version of their numbers`() throws {
        #expect(try HTTP.Version(major: .one, minor: .zero) == HTTP.Version(major: 1, minor: 0))
        #expect(try HTTP.Version(major: .zero, minor: .nine) == HTTP.Version(major: 0, minor: 9))
        #expect(HTTP.Version.Digit(rawValue: 10) == nil)
    }
}
