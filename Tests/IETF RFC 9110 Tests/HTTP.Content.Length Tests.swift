import Cardinal
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Content.Length Tests` {
    @Test(.tags(.`section 8.6`, .`rule Content-Length`))
    func `a length is read and written`() throws {
        let length = try #require(try HTTP.Content.Length([HTTP.Field.Value(unchecked: "3495")]))
        #expect(length.count == 3495)
        #expect(HTTP.Field.Value(contentLength: length).text == "3495")
        #expect(try HTTP.Content.Length([HTTP.Field.Value]()) == nil)
    }

    @Test(.tags(.`section 8.6`, .`rule Content-Length`))
    func `a repeated equal value is one value`() throws {
        let headers: HTTP.Message.Headers = [
            .init(name: .contentLength, value: .init(unchecked: "42, 042")),
            .init(name: .contentLength, value: .init(unchecked: "42")),
        ]
        #expect(try HTTP.Content.Length(headers)?.count == 42)
    }

    @Test(.tags(.`section 2.3`, .`section 8.6`, .`rule Content-Length`))
    func `differing, malformed and very large values are refused`() {
        #expect(throws: HTTP.Content.Length.Error.conflicting(["1", "2"])) {
            try HTTP.Content.Length([HTTP.Field.Value(unchecked: "1, 2")])
        }
        for text in ["", "1,", "-1", "0x1"] {
            #expect(throws: HTTP.Content.Length.Error.invalid(text)) {
                try HTTP.Content.Length([HTTP.Field.Value(unchecked: text)])
            }
        }
        let large = String(repeating: "9", count: 40)
        #expect(throws: HTTP.Content.Length.Error.excessive(large)) {
            try HTTP.Content.Length([HTTP.Field.Value(unchecked: large)])
        }
    }
}

extension `HTTP.Content.Length Tests` {
    @Test(.tags(.`section 8.6`, .`rule Content-Length`), arguments: ["0", "000"])
    func `zero is a length, however many digits it has`(_ text: String) throws {
        #expect(try HTTP.Content.Length([HTTP.Field.Value(unchecked: text)])?.count == 0)
    }

    @Test
    func `the largest length is read, and one more is refused, whatever zeros stand before it`() throws {
        let largest = String(UInt.max)
        #expect(try HTTP.Content.Length([HTTP.Field.Value(unchecked: "00" + largest)])?.count == Cardinal(UInt.max))
        #expect(throws: HTTP.Content.Length.Error.excessive("0" + largest + "0")) {
            try HTTP.Content.Length([HTTP.Field.Value(unchecked: "0" + largest + "0")])
        }
    }

    @Test
    func `each value is read before two that differ are refused, with all of them`() {
        let differing = [HTTP.Field.Value(unchecked: "1\t, 01"), HTTP.Field.Value(unchecked: " 2")]
        #expect(throws: HTTP.Content.Length.Error.conflicting(["1", "01", "2"])) { try HTTP.Content.Length(differing) }
        #expect(throws: HTTP.Content.Length.Error.invalid("x")) { try HTTP.Content.Length(differing + [HTTP.Field.Value(unchecked: "x")]) }
        #expect(throws: HTTP.Content.Length.Error.invalid("1 2")) { try HTTP.Content.Length([HTTP.Field.Value(unchecked: "1 2")]) }
    }

    @Test
    func `only the fields of its name give the length`() throws {
        let headers: HTTP.Message.Headers = [
            .init(name: .host, value: .init(unchecked: "1")),
            .init(name: .init(unchecked: "content-LENGTH"), value: .init(unchecked: "7")),
            .init(name: .age, value: .init(unchecked: "x")),
        ]
        #expect(try HTTP.Content.Length(headers)?.count == 7)
        #expect(try HTTP.Content.Length(HTTP.Message.Headers([headers[0]])) == nil)
    }
}
