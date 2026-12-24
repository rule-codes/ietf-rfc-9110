import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Expect Tests` {
    @Test
    func `100-continue is read without case and ignored from HTTP/1.0`() throws {
        let expect = try #require(HTTP.Expect(HTTP.Field.Value(unchecked: "100-Continue")))
        #expect(expect.expectsContinue(in: try HTTP.Version(major: 1, minor: 1)))
        #expect(!expect.expectsContinue(in: try HTTP.Version(major: 1, minor: 0)))
        #expect(HTTP.Field.Value(expect: .continue).text == "100-continue")
    }

    @Test
    func `an expectation with a value and parameters is held`() throws {
        let text = "a=\"b c\";d=e"
        let expect = try #require(HTTP.Expect(HTTP.Field.Value(unchecked: text)))
        #expect(expect.expectations.first?.value == "b c")
        #expect(expect.expectations.first?.isContinue == false)
        #expect(HTTP.Field.Value(expect: expect).text == text)
    }
}
