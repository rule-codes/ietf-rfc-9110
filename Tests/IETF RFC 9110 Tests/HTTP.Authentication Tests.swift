import Foundation
import Testing

@testable import IETF_RFC_9110

@Suite
struct `HTTP.Authentication Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
    @Suite struct Integration {}

    @Test(.timeLimit(.minutes(1)))
    func `Authentication scheme creation`() async throws {
        let basic = HTTP.Authentication.Scheme("Basic")
        #expect(basic.name == "Basic")

        let custom = HTTP.Authentication.Scheme("CustomScheme")
        #expect(custom.name == "CustomScheme")
    }

    @Test(.timeLimit(.minutes(1)))
    func `Standard authentication schemes`() async throws {
        #expect(HTTP.Authentication.Scheme.basic.name == "Basic")
        #expect(HTTP.Authentication.Scheme.bearer.name == "Bearer")
        #expect(HTTP.Authentication.Scheme.digest.name == "Digest")
        #expect(HTTP.Authentication.Scheme.negotiate.name == "Negotiate")
        #expect(HTTP.Authentication.Scheme.oauth.name == "OAuth")
    }

    @Test(.timeLimit(.minutes(1)))
    func `Scheme equality (case-insensitive)`() async throws {
        let basic1 = HTTP.Authentication.Scheme("Basic")
        let basic2 = HTTP.Authentication.Scheme("basic")
        let basic3 = HTTP.Authentication.Scheme("BASIC")

        #expect(basic1 == basic2)
        #expect(basic2 == basic3)
        #expect(basic1 == basic3)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Scheme hashable (case-insensitive)`() async throws {
        var set: Set<HTTP.Authentication.Scheme> = []
        set.insert("Basic")
        set.insert("basic")
        set.insert("Bearer")

        #expect(set.count == 2)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Challenge creation - simple`() async throws {
        let challenge = HTTP.Authentication.Challenge(scheme: .basic)

        #expect(challenge.scheme == .basic)
        #expect(challenge.parameters.isEmpty)
        #expect(challenge.realm == nil)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Challenge creation - with realm`() async throws {
        let challenge = try HTTP.Authentication.Challenge(scheme: .basic, realm: "API Access")

        #expect(challenge.scheme == .basic)
        #expect(challenge.realm == "API Access")
    }

    @Test(.timeLimit(.minutes(1)))
    func `Challenge creation - with parameters`() async throws {
        let challenge = HTTP.Authentication.Challenge(
            scheme: .bearer,
            parameters: try .init(["realm": "example", "scope": "read write"])
        )

        #expect(challenge.scheme == .bearer)
        #expect(challenge.parameters["Realm"] == "example")
        #expect(challenge.parameters["scope"] == "read write")
    }

    @Test(.timeLimit(.minutes(1)))
    func `Challenge header value - no parameters`() async throws {
        let challenge = HTTP.Authentication.Challenge(scheme: .basic)

        #expect(challenge.headerValue == "Basic")
    }

    @Test(.timeLimit(.minutes(1)))
    func `Challenge header value - with realm`() async throws {
        let challenge = try HTTP.Authentication.Challenge(scheme: .basic, realm: "API Access")

        let headerValue = challenge.headerValue
        #expect(headerValue.contains("Basic"))
        #expect(headerValue.contains("realm="))
        #expect(headerValue.contains("API Access"))
    }

    @Test(.timeLimit(.minutes(1)))
    func `Challenge header value - multiple parameters`() async throws {
        let challenge = HTTP.Authentication.Challenge(
            scheme: .bearer,
            parameters: try .init(["realm": "example", "scope": "read"])
        )

        let headerValue = challenge.headerValue
        #expect(headerValue.contains("Bearer"))
        #expect(headerValue.contains("realm="))
        #expect(headerValue.contains("scope="))
    }

    @Test(.timeLimit(.minutes(1)))
    func `Credentials creation`() async throws {
        let creds = HTTP.Authentication.Credentials(scheme: .bearer, token68: try .init("abc123"))

        #expect(creds.scheme == .bearer)
        #expect(creds.token68?.rawValue == "abc123")
    }

    @Test(.timeLimit(.minutes(1)))
    func `Credentials - basic authentication`() async throws {
        let creds = try HTTP.Authentication.Credentials.basic(username: "user", password: "pass")

        #expect(creds.scheme == .basic)

        let decoded = Data(base64Encoded: creds.token68?.rawValue ?? "")
        #expect(decoded != nil)

        let decodedString = String(data: decoded!, encoding: .utf8)
        #expect(decodedString == "user:pass")
    }

    @Test(.timeLimit(.minutes(1)))
    func `Credentials - basic authentication refuses a username containing a colon`() async throws {
        #expect(throws: HTTP.Authentication.Credentials.Error.usernameContainsColon) {
            try HTTP.Authentication.Credentials.basic(username: "us:er", password: "pass")
        }
        let creds = try HTTP.Authentication.Credentials.basic(username: "user", password: "pa:ss")
        #expect(creds.scheme == .basic)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Credentials - bearer token`() async throws {
        let creds = try HTTP.Authentication.Credentials.bearer("token123")

        #expect(creds.scheme == .bearer)
        #expect(creds.token68?.rawValue == "token123")
    }

    @Test(.timeLimit(.minutes(1)))
    func `Credentials header value`() async throws {
        let basic = try HTTP.Authentication.Credentials.basic(username: "user", password: "pass")
        #expect(basic.headerValue.hasPrefix("Basic "))

        let bearer = try HTTP.Authentication.Credentials.bearer("token123")
        #expect(bearer.headerValue == "Bearer token123")
    }

    @Test(.timeLimit(.minutes(1)))
    func `Scheme codable`() async throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        let encoded = try encoder.encode(HTTP.Authentication.Scheme.basic)
        let decoded = try decoder.decode(HTTP.Authentication.Scheme.self, from: encoded)

        #expect(decoded == .basic)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Challenge codable`() async throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        let challenge = try HTTP.Authentication.Challenge(scheme: .basic, realm: "API")
        let encoded = try encoder.encode(challenge)
        let decoded = try decoder.decode(HTTP.Authentication.Challenge.self, from: encoded)

        #expect(decoded == challenge)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Credentials codable`() async throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        let creds = try HTTP.Authentication.Credentials.bearer("token123")
        let encoded = try encoder.encode(creds)
        let decoded = try decoder.decode(HTTP.Authentication.Credentials.self, from: encoded)

        #expect(decoded == creds)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Scheme description`() async throws {
        #expect(HTTP.Authentication.Scheme.basic.description == "Basic")
        #expect(HTTP.Authentication.Scheme.bearer.description == "Bearer")
    }

    @Test(.timeLimit(.minutes(1)))
    func `Challenge description`() async throws {
        let challenge = try HTTP.Authentication.Challenge(scheme: .basic, realm: "API")
        let description = challenge.description

        #expect(description.contains("Basic"))
        #expect(description.contains("realm"))
    }

    @Test(.timeLimit(.minutes(1)))
    func `Credentials description`() async throws {
        let creds = try HTTP.Authentication.Credentials.bearer("token123")
        #expect(creds.description == "Bearer token123")
    }

    @Test(.timeLimit(.minutes(1)))
    func `Scheme string literal`() async throws {
        let scheme: HTTP.Authentication.Scheme = "Basic"
        #expect(scheme == .basic)
    }
}
