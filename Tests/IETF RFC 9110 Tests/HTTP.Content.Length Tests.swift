import Cardinal
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Content.Length Tests` {
    @Test
    func `a length is read and written`() throws {
        let length = try #require(try HTTP.Content.Length([HTTP.Field.Value(unchecked: "3495")]))
        #expect(length.count == 3495)
        #expect(HTTP.Field.Value(contentLength: length).text == "3495")
        #expect(try HTTP.Content.Length([HTTP.Field.Value]()) == nil)
    }

    @Test
    func `a repeated equal value is one value`() throws {
        let headers: HTTP.Message.Headers = [
            .init(name: .contentLength, value: .init(unchecked: "42, 042")),
            .init(name: .contentLength, value: .init(unchecked: "42")),
        ]
        #expect(try HTTP.Content.Length(headers)?.count == 42)
    }

    @Test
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
    @Test(arguments: ["0", "000"])
    func `zero is a length, however many digits it has`(_ text: String) throws {
        #expect(try HTTP.Content.Length([HTTP.Field.Value(unchecked: text)])?.count == 0)
    }
}
