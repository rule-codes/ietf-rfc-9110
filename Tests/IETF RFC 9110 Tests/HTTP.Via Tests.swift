import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Via Tests` {
    @Test(.tags(.`section 7.6.3`, .`rule Via`, .`rule pseudonym`, .`rule received-by`, .`rule received-protocol`))
    func `the example of section 7.6.3 is read and written`() throws {
        let text = "1.0 fred, 1.1 p.example.net"
        let via = try #require(HTTP.Via(HTTP.Field.Value(unchecked: text)))
        #expect(via.members.map(\.receivedBy.rawValue) == ["fred", "p.example.net"])
        #expect(via.members.map(\.protocolName) == [nil, nil])
        #expect(HTTP.Field.Value(via: via).text == text)
        #expect(HTTP.Field.Name.via.rawValue == "Via")
    }

    @Test(.tags(.`section 7.6.3`, .`rule Via`, .`rule pseudonym`, .`rule received-by`, .`rule received-protocol`))
    func `a protocol name, a port and a comment with a comma are held`() throws {
        let text = "HTTP/1.1 proxy:8080 (a, b), 1.0 lucy"
        let via = try #require(HTTP.Via(HTTP.Field.Value(unchecked: text)))
        #expect(via.members.count == 2)
        #expect(via.members.first?.comment?.description == "(a, b)")
        #expect(HTTP.Field.Value(via: via).text == text)
    }

    @Test(.tags(.`section 7.6.3`, .`rule Via`, .`rule pseudonym`, .`rule received-by`, .`rule received-protocol`), arguments: ["1.1", "1.1 a:99999", "1.1 a b"])
    func `a member outside the grammar is refused`(_ text: String) {
        #expect(HTTP.Via(HTTP.Field.Value(unchecked: text)) == nil)
    }
}

extension `HTTP.Via Tests` {
    @Test(arguments: ["@", "HTTP/ a", "HTTP/1.1", "1.1 a (b", "1.1 @"])
    func `a member without a version, a receiver or the end of its comment is refused`(_ text: String) {
        #expect(HTTP.Via(HTTP.Field.Value(unchecked: text)) == nil)
    }

    @Test
    func `a colon without digits states no port`() {
        #expect(HTTP.Via(HTTP.Field.Value(unchecked: "1.1 a:"))?.members.first?.port == nil)
    }
}
