import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Comment Tests` {
    @Test
    func `a comment nests and quotes parentheses`() throws {
        let comment = try #require(HTTP.Comment(HTTP.Field.Value(unchecked: "(a (b \\) c) d)")))
        #expect(comment.contents == [.text("a "), .comment(HTTP.Comment([.text("b ) c")])), .text(" d")])
        #expect(comment.description == "(a (b \\) c) d)")
    }

    @Test
    func `an open or too deeply nested comment is refused`() {
        #expect(HTTP.Comment(HTTP.Field.Value(unchecked: "(a (b)")) == nil)
        let deep = String(repeating: "(", count: 100) + String(repeating: ")", count: 100)
        #expect(HTTP.Comment(HTTP.Field.Value(unchecked: deep)) == nil)
    }
}
