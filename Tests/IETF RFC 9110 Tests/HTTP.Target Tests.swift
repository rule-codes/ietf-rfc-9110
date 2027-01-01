import IETF_RFC_3986
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Target Tests` {
    @Test(
        .tags(.`section 4.1`, .`rule absolute-path`),
        arguments: [
            ("/apps", ["apps"], nil),
            ("//apps", ["", "apps"], nil),
            ("/apps/", ["apps", ""], nil),
            ("/", [], nil),
            ("/apps?price=free", ["apps"], "price=free"),
            ("/apps?x", ["apps"], "x"),
            ("/apps?", ["apps"], ""),
        ] as [(String, [String], String?)]
    )
    func `a target that starts with a slash is origin-form, its path kept segment by segment`(
        text: String,
        segments: [String],
        query: String?
    ) throws {
        guard case .origin(let path, let found) = HTTP.Target(unchecked: text) else {
            Issue.record("\(text) is not origin-form")
            return
        }
        #expect(path.isAbsolute)
        #expect(path.segments == segments)
        #expect(found?.description == query)
    }

    @Test
    func `a target whose query is not a URI query is kept as written`() {
        #expect(
            HTTP.Target(unchecked: "/apps?q=%zz") == .resource(IETF.RFC.`3986`.URI(unchecked: "/apps?q=%zz"))
        )
    }

    @Test(arguments: [
        "/apps", "//apps", "/apps/", "/", "/apps?price=free", "/apps?x", "/apps?", "/apps?q=%zz",
        "https://example.com/a?b",
    ])
    func `an origin-form target or a URI reads back as it was written`(text: String) {
        #expect(HTTP.Target(unchecked: text).reference == text)
    }

    @Test
    func `an asterisk has no reference`() {
        #expect(HTTP.Target.asterisk.reference == nil)
    }

    @Test
    func `an absolute URI stays a resource`() throws {
        #expect(
            HTTP.Target(unchecked: "https://example.com//apps")
                == .resource(try IETF.RFC.`3986`.URI("https://example.com//apps"))
        )
    }

    @Test
    func `a target gives its query, whichever form holds it`() throws {
        #expect(HTTP.Target(unchecked: "/licence/thanks?payment=p").query?.rawValue == "payment=p")
        #expect(HTTP.Target(unchecked: "https://example.com/a?b=c").query?.rawValue == "b=c")
        #expect(HTTP.Target(unchecked: "/apps").query == nil)
        #expect(HTTP.Target.asterisk.query == nil)
    }

    @Test(.tags(.`rule absolute-path`))
    func `a target gives its path, whichever form holds it`() throws {
        #expect(HTTP.Target(unchecked: "//apps?x").path?.segments == ["", "apps"])
        #expect(HTTP.Target(unchecked: "https://example.com/a/b?c").path?.segments == ["a", "b"])
        #expect(HTTP.Target(unchecked: "/apps?q=%zz").path?.segments == ["apps"])
        #expect(HTTP.Target.asterisk.path == nil)
        #expect(HTTP.Target(unchecked: "https://example.com?c").path == nil)
    }

    @Test(.tags(.`section 9.3.7`, .`rule absolute-path`))
    func `a checked target reads origin-form, absolute-form and an asterisk`() throws {
        #expect(try HTTP.Target("/apps?price=free") == HTTP.Target(unchecked: "/apps?price=free"))
        #expect(try HTTP.Target("/") == .origin(path: try IETF.RFC.`3986`.URI.Path("/"), query: nil))
        #expect(try HTTP.Target("https://example.com/a?b") == .resource(try IETF.RFC.`3986`.URI("https://example.com/a?b")))
        #expect(try HTTP.Target("*") == .asterisk)
    }

    @Test
    func `a checked target refuses what no form of a request target holds`() {
        #expect(throws: HTTP.Target.Error.empty) { try HTTP.Target("") }
        #expect(throws: HTTP.Target.Error.relative("apps")) { try HTTP.Target("apps") }
        #expect(throws: (any Swift.Error).self) { try HTTP.Target("/apps?q=%zz") }
    }
}

extension `HTTP.Target Tests` {
    @Test(arguments: [("/a?", ""), ("/a?b?c", "b?c")])
    func `a checked target's query is all that follows the first question mark`(_ text: String, _ query: String) throws {
        #expect(try HTTP.Target(text).query?.description == query)
        #expect(HTTP.Target(unchecked: text).query?.description == query)
        #expect(try HTTP.Target(text).path?.segments == ["a"])
    }
}

extension `HTTP.Target Tests` {
    @Test
    func `a refusal says which part of the target is wrong`() {
        #expect {
            try HTTP.Target("http://[")
        } throws: { error in
            if case HTTP.Target.Error.resource? = error as? HTTP.Target.Error { true } else { false }
        }
        #expect {
            try HTTP.Target("/%zz")
        } throws: { error in
            if case HTTP.Target.Error.path? = error as? HTTP.Target.Error { true } else { false }
        }
        #expect {
            try HTTP.Target("/a?%zz")
        } throws: { error in
            if case HTTP.Target.Error.query? = error as? HTTP.Target.Error { true } else { false }
        }
    }
}

extension `HTTP.Target Tests` {
    @Test(
        .tags(.`section 4.2.1`, .`section 4.2.2`, .`section 4.2.4`, .`rule http-URI`, .`rule https-URI`),
        arguments: ["http://user@example.com/", "https://user:secret@example.com/", "http:///a", "https://:443/a", "http:/a"]
    )
    func `an http target with user information or without a host is refused`(_ text: String) {
        #expect(throws: HTTP.Target.Error.resource(.invalidURI(text))) { try HTTP.Target(text) }
    }

    @Test(.tags(.`section 4.2.1`, .`section 4.2.2`, .`rule http-URI`, .`rule https-URI`), arguments: ["http://example.com", "https://EXAMPLE.com:/a@b?c@d", "ftp://user@example.com/a", "urn:a:b"])
    func `an absolute target that names its host, or of another scheme, is read`(_ text: String) throws {
        #expect(try HTTP.Target(text) == .resource(try IETF.RFC.`3986`.URI(text)))
    }
}
