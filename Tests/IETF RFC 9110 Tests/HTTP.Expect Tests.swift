import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Expect Tests` {
    @Test(.tags(.`section 10.1.1`, .`rule Expect`, .`rule expectation`))
    func `100-continue is read without case and ignored from HTTP/1.0`() throws {
        let expect = try #require(HTTP.Expect(HTTP.Field.Value(unchecked: "100-Continue")))
        #expect(expect.expectsContinue(in: try HTTP.Version(major: 1, minor: 1)))
        #expect(!expect.expectsContinue(in: try HTTP.Version(major: 1, minor: 0)))
        #expect(HTTP.Field.Value(expect: .continue).text == "100-continue")
    }

    @Test(.tags(.`section 10.1.1`, .`rule Expect`, .`rule expectation`))
    func `an expectation with a value and parameters is held`() throws {
        let text = "a=\"b c\";d=e"
        let expect = try #require(HTTP.Expect(HTTP.Field.Value(unchecked: text)))
        #expect(expect.expectations.first?.value == "b c")
        #expect(expect.expectations.first?.isContinue == false)
        #expect(HTTP.Field.Value(expect: expect).text == text)
    }
}

extension `HTTP.Expect Tests` {
    @Test(.tags(.`section 10.1.1`, .`rule Expect`, .`rule expectation`), arguments: ["@", "a=", "a=b;c", "a=b;c="])
    func `an expectation outside the grammar is refused`(_ text: String) {
        #expect(HTTP.Expect(HTTP.Field.Value(unchecked: text)) == nil)
    }
}

extension `HTTP.Expect Tests` {
    @Test
    func `a quoted value is read without its escapes and written with them`() throws {
        let text = #"a="b\"\\é""#
        let expect = try #require(HTTP.Expect(HTTP.Field.Value(unchecked: text)))
        #expect(expect.expectations.first?.value == #"b"\é"#)
        #expect(HTTP.Field.Value(expect: expect).text == text)
    }

    @Test
    func `an empty value is written as an empty quoted string`() throws {
        let expectation = HTTP.Expect.Expectation(name: try HTTP.Token("a"), value: "")
        #expect(HTTP.Field.Value(expect: HTTP.Expect([expectation])).text == #"a="""#)
    }

    @Test(arguments: [#"a="b"#, #"a="b\"#, "a=\"b\u{1}\"", "a=\"\\\u{1}\""])
    func `an open quoted string or one with a control character is refused`(_ text: String) {
        #expect(HTTP.Expect(HTTP.Field.Value(unchecked: text)) == nil)
    }
}

extension `HTTP.Expect Tests` {
    @Test
    func `a control character in a value is written as a space`() throws {
        let expectation = HTTP.Expect.Expectation(
            name: try HTTP.Token("a"),
            value: "b\r\nc",
            parameters: [.init(name: try HTTP.Token("d"), value: "\u{0}\t")]
        )
        #expect(HTTP.Field.Value(expect: HTTP.Expect([expectation])).text == "a=\"b  c\";d=\" \t\"")
    }
}
