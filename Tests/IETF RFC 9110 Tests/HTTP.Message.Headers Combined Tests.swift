import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Message.Headers Combined Tests` {
    @Test(.tags(.`section 5.2`, .`section 5.3`))
    func `the example of section 5.2 is one list`() throws {
        let headers: HTTP.Message.Headers = [
            try .init(name: "Example-Field", value: "Foo, Bar"),
            try .init(name: "example-field", value: "Baz"),
        ]
        let name = try HTTP.Field.Name("Example-Field")
        #expect(headers.combined(name)?.text == "Foo, Bar, Baz")
        #expect(headers.combined(.date) == nil)
    }

    @Test(.tags(.`section 5.3`))
    func `Set-Cookie lines are not combined`() {
        let one = HTTP.Field(name: .setCookie, value: .init(unchecked: "a=1"))
        #expect(HTTP.Message.Headers([one]).combined(.setCookie) == one.value)
        #expect(HTTP.Message.Headers([one, one]).combined(.setCookie) == nil)
    }
}
