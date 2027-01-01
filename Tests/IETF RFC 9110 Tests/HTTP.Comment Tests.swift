import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Comment Tests` {
    @Test(.tags(.`rule comment`))
    func `a comment nests and quotes parentheses`() throws {
        let comment = try #require(HTTP.Comment(HTTP.Field.Value(unchecked: "(a (b \\) c) d)")))
        #expect(comment.contents == [.text("a "), .comment(HTTP.Comment([.text("b ) c")])), .text(" d")])
        #expect(comment.description == "(a (b \\) c) d)")
    }

    @Test(.tags(.`rule comment`))
    func `an open or too deeply nested comment is refused`() {
        #expect(HTTP.Comment(HTTP.Field.Value(unchecked: "(a (b)")) == nil)
        let deep = String(repeating: "(", count: 100) + String(repeating: ")", count: 100)
        #expect(HTTP.Comment(HTTP.Field.Value(unchecked: deep)) == nil)
    }
}

extension `HTTP.Comment Tests` {
    @Test(arguments: ["(a\u{1})", "(a\\", "(a\\\u{1})", "(a) b", "a"])
    func `a comment with a control character, or one that ends in a backslash, is refused`(_ text: String) {
        #expect(HTTP.Comment(HTTP.Field.Value(unchecked: text)) == nil)
    }
}

extension `HTTP.Comment Tests` {
    @Test
    func `a comment nests at most 32 deep`() {
        func nested(_ depth: Int) -> HTTP.Field.Value {
            HTTP.Field.Value(unchecked: String(repeating: "(", count: depth) + String(repeating: ")", count: depth))
        }
        #expect(HTTP.Comment(nested(32)) != nil)
        #expect(HTTP.Comment(nested(33)) == nil)
    }

    @Test
    func `a backslash in a comment is written escaped`() {
        #expect(HTTP.Comment([.text("a\\b")]).description == "(a\\\\b)")
    }
}

extension `HTTP.Comment Tests` {
    @Test(.tags(.`rule comment`))
    func `a control character in a comment is written as a space`() {
        #expect(HTTP.Comment([.text("a\r\nb\u{7F}\t")]).description == "(a  b \t)")
    }
}
