import IETF_RFC_3986
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Location Tests` {
    @Test(
        arguments: [
            ("http://www.example.org/~tim", "/People.html#tim", "http://www.example.org/People.html#tim"),
            (
                "http://www.example.org/index.html#larry", "http://www.example.net/index.html",
                "http://www.example.net/index.html#larry"
            ),
        ]
    )
    func `the examples of section 10.2.2 resolve against the target`(
        _ original: String,
        _ location: String,
        _ expected: String
    ) throws {
        let value = try #require(HTTP.Location(HTTP.Field.Value(unchecked: location)))
        let resolved = try value.resolved(against: try IETF.RFC.`3986`.URI(original), status: .seeOther)
        #expect(resolved.value == expected)
        #expect(HTTP.Field.Value(location: value).text == location)
    }

    @Test
    func `a 201 response inherits no fragment`() throws {
        let value = try #require(HTTP.Location(HTTP.Field.Value(unchecked: "/b")))
        let original = try IETF.RFC.`3986`.URI("http://example.org/a#x")
        #expect(try value.resolved(against: original, status: .created).value == "http://example.org/b")
    }
}

extension `HTTP.Location Tests` {
    @Test(arguments: ["a b", "%zz"])
    func `text that is no URI reference is refused`(_ text: String) {
        #expect(HTTP.Location(HTTP.Field.Value(unchecked: text)) == nil)
    }
}
