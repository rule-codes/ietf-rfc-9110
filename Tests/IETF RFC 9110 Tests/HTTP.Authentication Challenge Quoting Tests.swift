import Testing

@testable import IETF_RFC_9110

enum `HTTP.Authentication Challenge Quoting Tests` {}

extension `HTTP.Authentication Challenge Quoting Tests` {
    @Suite
    struct `Authentication challenge quoting` {
        @Test
        func `a value with a quote or backslash is quoted and escaped`() throws {
            let challenge = try IETF.RFC.`9110`.Authentication.Challenge(scheme: .basic, realm: #"say "hi" \ x"#)
            #expect(challenge.headerValue == #"Basic realm="say \"hi\" \\ x""#)
        }

        @Test(arguments: ["a;b", "a@b", "(x)", "a/b"])
        func `a value that is not a token is quoted`(_ value: String) throws {
            let challenge = try IETF.RFC.`9110`.Authentication.Challenge(scheme: .basic, realm: value)
            #expect(challenge.headerValue == "Basic realm=\"\(value)\"")
        }

        @Test
        func `an empty value is an empty quoted string`() throws {
            let challenge = try IETF.RFC.`9110`.Authentication.Challenge(scheme: .basic, realm: "")
            #expect(challenge.headerValue == #"Basic realm="""#)
        }

        @Test
        func `a realm that is a token is quoted all the same`() throws {
            let challenge = try IETF.RFC.`9110`.Authentication.Challenge(scheme: .basic, realm: "simple")
            #expect(challenge.headerValue == #"Basic realm="simple""#)
        }

        @Test
        func `a token value of another parameter stays unquoted`() throws {
            let challenge = IETF.RFC.`9110`.Authentication.Challenge(
                scheme: .digest,
                parameters: try .init(["algorithm": "SHA-256"])
            )
            #expect(challenge.headerValue == "Digest algorithm=SHA-256")
        }

        @Test
        func `several challenges are written in one field value, parted by commas`() throws {
            let challenges = [
                try IETF.RFC.`9110`.Authentication.Challenge(scheme: .basic, realm: "a"),
                IETF.RFC.`9110`.Authentication.Challenge(scheme: .digest),
            ]
            #expect(IETF.RFC.`9110`.Authentication.Challenge.headerValue(of: challenges) == #"Basic realm="a", Digest"#)
        }
    }
}
