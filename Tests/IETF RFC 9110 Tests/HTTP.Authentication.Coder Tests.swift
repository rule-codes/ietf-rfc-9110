#if Coder
    import Byte
    import Foundation
    import IETF_RFC_9110
    import Parser
    import Serializer
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite
    struct `HTTP.Authentication.Coder Tests` {

        @Test(.tags(.`section 11.3`, .`rule challenge`), .hang)
        func `Challenge parsing - scheme only`() async throws {
            let challenge = HTTP.Authentication.Challenge.parse("Basic")

            #expect(challenge?.scheme == .basic)
            #expect(challenge?.parameters.isEmpty == true)
        }

        @Test(.hang)
        func `Challenge parsing - with parameters`() async throws {
            let challenge = HTTP.Authentication.Challenge.parse("Basic realm=\"API Access\"")

            #expect(challenge?.scheme == .basic)
            #expect(challenge?.parameters["realm"] == "API Access")
        }

        @Test(.hang)
        func `Challenge parsing - multiple parameters`() async throws {
            let challenge = HTTP.Authentication.Challenge.parse(
                "Bearer realm=\"example\", scope=\"read write\""
            )

            #expect(challenge?.scheme == .bearer)
            #expect(challenge?.parameters["realm"] == "example")
            #expect(challenge?.parameters["scope"] == "read write")
        }

        @Test(.hang)
        func `Credentials parsing`() async throws {
            let creds = HTTP.Authentication.Credentials.parse("Bearer abc123")

            #expect(creds?.scheme == .bearer)
            #expect(creds?.token68?.rawValue == "abc123")
        }

        @Test(.hang)
        func `Credentials parsing - with whitespace`() async throws {
            let creds = HTTP.Authentication.Credentials.parse("  Bearer   abc123  ")

            #expect(creds?.scheme == .bearer)
            #expect(creds?.token68?.rawValue == "abc123")
        }

        @Test(.hang)
        func `Credentials parsing - invalid`() async throws {
            let invalid = HTTP.Authentication.Credentials.parse("Invalid/Format")

            #expect(invalid == nil)
        }

    }
    extension `HTTP.Authentication.Coder Tests` {
        @Test(.tags(.`section 11.3`, .`rule challenge`))
        func `a challenge is read with its parameters and written back`() throws {
            let challenge = try #require(HTTP.Authentication.Challenge.parse("Basic realm=\"a\", charset=UTF-8"))
            #expect(challenge.parameters == (try .init(["realm": "a", "charset": "UTF-8"])))
            var buffer: [Byte] = []
            try HTTP.Authentication.Challenge.coder.serialize(challenge, into: &buffer)
            var input = buffer[...]
            #expect(try HTTP.Authentication.Challenge.coder.parse(&input) == challenge)
            #expect(HTTP.Authentication.Challenge.parse("Basic")?.parameters.isEmpty == true)
            #expect(HTTP.Authentication.Challenge.parse("") == nil)
        }

        @Test
        func `credentials hold a scheme alone`() {
            #expect(HTTP.Authentication.Credentials.parse("Bearer abc")?.token68?.rawValue == "abc")
            #expect(HTTP.Authentication.Credentials.parse("Bearer") == .init(scheme: .bearer))
            #expect(HTTP.Authentication.Credentials.parse("") == nil)
        }
    }
#endif
