import IETF_RFC_3986
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Content.Identity Tests` {
    @Test(
        .tags(.`section 6.4.1`, .`section 6.4.2`, .`section 9.3.1`, .`section 9.3.2`, .`section 9.3.3`, .`section 15.3.1`, .`section 15.3.4`, .`section 15.3.5`, .`section 15.4.5`),
        arguments: [
            (.head, 200, nil, .absent),
            (.get, 204, nil, .absent),
            (.get, 304, nil, .absent),
            (.get, 200, nil, .target),
            (.get, 203, nil, .transformed),
            (.get, 206, nil, .part),
            (.post, 200, "/a", .target),
            (.post, 200, nil, .unidentified),
        ] as [(HTTP.Method, Int, String?, HTTP.Content.Identity)]
    )
    func `the rules of section 6.4.2 apply in order to a response`(
        _ method: HTTP.Method,
        _ code: Int,
        _ location: String?,
        _ expected: HTTP.Content.Identity
    ) throws {
        let fields = location.map { [HTTP.Field(name: .contentLocation, value: .init(unchecked: $0))] } ?? []
        let identity = HTTP.Content.Identity(
            responseTo: method,
            target: try IETF.RFC.`3986`.URI("http://example.org/a"),
            status: HTTP.Status(code),
            headers: HTTP.Message.Headers(fields)
        )
        #expect(identity == expected)
    }

    @Test(.tags(.`section 6.4.2`))
    func `a different Content-Location is asserted, in a request too`() throws {
        let target = try IETF.RFC.`3986`.URI("http://example.org/a")
        let other = try IETF.RFC.`3986`.URI("http://example.org/b")
        let headers: HTTP.Message.Headers = [.init(name: .contentLocation, value: .init(unchecked: "/b"))]
        #expect(HTTP.Content.Identity(requestHeaders: headers, target: target) == .asserted(other))
        #expect(HTTP.Content.Identity(requestHeaders: [], target: target) == .unidentified)
        let created = HTTP.Content.Identity(responseTo: .post, target: target, status: .created, headers: headers)
        #expect(created == .asserted(other))
    }
}

extension `HTTP.Content.Identity Tests` {
    @Test
    func `a Content-Location that cannot be resolved identifies nothing`() throws {
        let headers: HTTP.Message.Headers = [.init(name: .contentLocation, value: .init(unchecked: "b"))]
        let relative = try IETF.RFC.`3986`.URI("a")
        #expect(HTTP.Content.Identity(requestHeaders: headers, target: relative) == .unidentified)
    }
}

extension `HTTP.Content.Identity Tests` {
    @Test(
        .tags(.`section 6.4.1`, .`section 9.3.6`, .`section 15.2`),
        arguments: [
            (.get, 100, .absent), (.post, 103, .absent), (.connect, 200, .absent), (.connect, 299, .absent),
            (.connect, 407, .asserted), (.post, 299, .asserted),
        ] as [(HTTP.Method, Int, Presence)]
    )
    func `an interim response and a tunnel have no content, whatever their Content-Location`(
        _ method: HTTP.Method,
        _ code: Int,
        _ expected: Presence
    ) throws {
        let identity = HTTP.Content.Identity(
            responseTo: method,
            target: try IETF.RFC.`3986`.URI("http://example.org/a"),
            status: HTTP.Status(code),
            headers: [.init(name: .contentLocation, value: .init(unchecked: "/b"))]
        )
        let asserted = HTTP.Content.Identity.asserted(try IETF.RFC.`3986`.URI("http://example.org/b"))
        #expect(identity == (expected == .absent ? .absent : asserted))
    }

    enum Presence { case absent, asserted }
}
