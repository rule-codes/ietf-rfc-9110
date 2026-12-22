#if Coder
    import Byte
    import Foundation
    import IETF_RFC_9110
    import Parser
    import Serializer
    import Testing

    @Suite
    struct `HTTP.Authentication.Coder Tests` {

        @Test(.timeLimit(.minutes(1)))
        func `Challenge parsing - scheme only`() async throws {
            let challenge = HTTP.Authentication.Challenge.parse("Basic")

            #expect(challenge?.scheme == .basic)
            #expect(challenge?.parameters.isEmpty == true)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Challenge parsing - with parameters`() async throws {
            let challenge = HTTP.Authentication.Challenge.parse("Basic realm=\"API Access\"")

            #expect(challenge?.scheme == .basic)
            #expect(challenge?.parameters["realm"] == "API Access")
        }

        @Test(.timeLimit(.minutes(1)))
        func `Challenge parsing - multiple parameters`() async throws {
            let challenge = HTTP.Authentication.Challenge.parse(
                "Bearer realm=\"example\", scope=\"read write\""
            )

            #expect(challenge?.scheme == .bearer)
            #expect(challenge?.parameters["realm"] == "example")
            #expect(challenge?.parameters["scope"] == "read write")
        }

        @Test(.timeLimit(.minutes(1)))
        func `Credentials parsing`() async throws {
            let creds = HTTP.Authentication.Credentials.parse("Bearer abc123")

            #expect(creds?.scheme == .bearer)
            #expect(creds?.token == "abc123")
        }

        @Test(.timeLimit(.minutes(1)))
        func `Credentials parsing - with whitespace`() async throws {
            let creds = HTTP.Authentication.Credentials.parse("  Bearer   abc123  ")

            #expect(creds?.scheme == .bearer)
            #expect(creds?.token == "abc123")
        }

        @Test(.timeLimit(.minutes(1)))
        func `Credentials parsing - invalid`() async throws {
            let invalid = HTTP.Authentication.Credentials.parse("InvalidFormat")

            #expect(invalid == nil)
        }

    }
    extension `HTTP.Authentication.Coder Tests` {
        @Test
        func `a challenge is read with its parameters and written back`() throws {
            let challenge = try #require(HTTP.Authentication.Challenge.parse("Basic realm=\"a\", charset=UTF-8"))
            #expect(challenge.parameters == ["realm": "a", "charset": "UTF-8"])
            var buffer: [Byte] = []
            try HTTP.Authentication.Challenge.coder.serialize(challenge, into: &buffer)
            var input = buffer[...]
            #expect(try HTTP.Authentication.Challenge.coder.parse(&input) == challenge)
            #expect(HTTP.Authentication.Challenge.parse("Basic")?.parameters == [:])
            #expect(HTTP.Authentication.Challenge.parse("") == nil)
        }

        @Test
        func `credentials need a scheme and a token`() {
            #expect(HTTP.Authentication.Credentials.parse("Bearer abc")?.token == "abc")
            #expect(HTTP.Authentication.Credentials.parse("Bearer") == nil)
        }
    }
#endif
