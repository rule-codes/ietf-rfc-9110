import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Method Tests` {
    @Test
    func `Standard methods retain their semantics`() {
        #expect(HTTP.Method.get.isSafe)
        #expect(HTTP.Method.get.isIdempotent)
        #expect(!HTTP.Method.post.isSafe)
        #expect(HTTP.Method(rawValue: "PATCH") == .patch)
    }
}

extension `HTTP.Method Tests` {
    @Test(
        arguments: [
            (.get, "GET", true, true, true),
            (.head, "HEAD", true, true, true),
            (.post, "POST", false, false, true),
            (.put, "PUT", false, true, false),
            (.delete, "DELETE", false, true, false),
            (.connect, "CONNECT", false, false, false),
            (.options, "OPTIONS", true, true, false),
            (.trace, "TRACE", true, true, false),
            (.patch, "PATCH", false, false, false),
        ] as [(HTTP.Method, String, Bool, Bool, Bool)]
    )
    func `a registered method has its token and properties however it is made`(
        _ method: HTTP.Method,
        _ token: String,
        _ safe: Bool,
        _ idempotent: Bool,
        _ cacheable: Bool
    ) {
        #expect(method.rawValue == token)
        #expect(method.description == token)
        #expect(method.isSafe == safe)
        #expect(method.isIdempotent == idempotent)
        #expect(method.isCacheable == cacheable)
        #expect(HTTP.Method(token) == method)
        #expect(Set([method, HTTP.Method(rawValue: token)]).count == 1)
        #expect(HTTP.Method.allCases.contains(method))
    }

    @Test(arguments: ["", "GE T", "GET\r\n", "a/b", "é"])
    func `text that is no token makes no method`(_ text: String) {
        #expect(HTTP.Method(rawValue: text) == nil)
    }

    @Test
    func `a string literal names a method, registered or not`() {
        let get: HTTP.Method = "GET"
        let other: HTTP.Method = "PURGE"
        #expect(get == .get)
        #expect(!other.isSafe)
        #expect(HTTP.Method.allCases.count == 9)
    }
}
