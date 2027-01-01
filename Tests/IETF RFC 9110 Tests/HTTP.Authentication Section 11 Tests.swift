import Foundation
import Testing

@testable import IETF_RFC_9110

#if Coder
    import Byte
    import Parser
    import Serializer
#endif

@Suite
struct `HTTP.Authentication Section 11 Tests` {
    @Test(.tags(.`section 11.5`))
    func `a sender writes realm only as a quoted string`() throws {
        let challenge = try HTTP.Authentication.Challenge(scheme: .basic, realm: "simple")
        #expect(challenge.headerValue == #"Basic realm="simple""#)
        #expect(try HTTP.Authentication.Parameters(["REALM": "a"]).headerValue == #"REALM="a""#)
    }

    @Test(.tags(.`section 11.2`, .`rule auth-param`, .`rule token68`))
    func `parameter names are matched without case`() throws {
        let challenge = HTTP.Authentication.Challenge(scheme: .basic, parameters: try .init(["Realm": "x"]))
        #expect(challenge.realm == "x")
        #expect(challenge.parameters["REALM"] == "x")
    }

    @Test
    func `a challenge holds a token68, and parameters are built from a sequence and described as sent`() throws {
        let token = HTTP.Authentication.Challenge(scheme: .negotiate, token68: try .init("YWJj/ZA=="))
        #expect(token.headerValue == "Negotiate YWJj/ZA==")
        let pairs = try HTTP.Authentication.Parameters(["b": "1", "a": "c d"])
        let copy = try HTTP.Authentication.Parameters(pairs.elements)
        #expect(copy == pairs)
        #expect(copy.description == #"b=1, a="c d""#)
    }

    @Test(.tags(.`section 11.2`, .`rule auth-param`, .`rule token68`))
    func `each parameter name occurs once and the order is kept`() throws {
        let parameters = try HTTP.Authentication.Parameters(["b": "1", "a": "2"])
        #expect(parameters.elements.map(\.name.rawValue) == ["b", "a"])
        #expect(throws: HTTP.Authentication.Parameters.Error.repeated(try .init("A"))) {
            try HTTP.Authentication.Parameters(["a": "1", "A": "2"])
        }
        #expect(throws: HTTP.Authentication.Parameters.Error.invalidValueCharacter(0x0A)) {
            try HTTP.Authentication.Parameters(["a": "1\n2"])
        }
    }

    @Test(.tags(.`section 11.2`, .`rule auth-param`, .`rule token68`))
    func `a token68 holds base64 with its padding and nothing after it`() throws {
        #expect(try HTTP.Authentication.Token68("YWJj/ZA==").rawValue == "YWJj/ZA==")
        #expect(throws: HTTP.Authentication.Token68.Error.empty) { try HTTP.Authentication.Token68("") }
        #expect(throws: HTTP.Authentication.Token68.Error.invalidCharacter(0x3D)) { try HTTP.Authentication.Token68("=") }
        #expect(throws: HTTP.Authentication.Token68.Error.invalidCharacter(0x61)) { try HTTP.Authentication.Token68("a=a") }
    }

    @Test(.tags(.`section 11.4`, .`section 11.6.2`, .`section 11.7.2`, .`rule Authorization`, .`rule Proxy-Authorization`, .`rule credentials`))
    func `credentials hold a scheme alone or a token68 or parameters`() throws {
        #expect(HTTP.Authentication.Credentials(scheme: .basic).headerValue == "Basic")
        let token = HTTP.Authentication.Credentials(scheme: .negotiate, token68: try .init("YWJj/ZA=="))
        #expect(token.headerValue == "Negotiate YWJj/ZA==")
        let digest = HTTP.Authentication.Credentials(scheme: .digest, parameters: try .init(["username": "Mufasa"]))
        #expect(digest.headerValue == "Digest username=Mufasa")
        for credentials in [token, digest] {
            let data = try JSONEncoder().encode(credentials)
            #expect(try JSONDecoder().decode(HTTP.Authentication.Credentials.self, from: data) == credentials)
        }
    }

    @Test(.tags(.`section 11.6.3`, .`section 11.7.3`, .`rule Authentication-Info`, .`rule Proxy-Authentication-Info`))
    func `authentication information fields have their names`() {
        #expect(HTTP.Field.Name.authenticationInfo.rawValue == "Authentication-Info")
        #expect(HTTP.Field.Name.proxyAuthenticationInfo.rawValue == "Proxy-Authentication-Info")
    }

    @Test(.tags(.`section 11.5`))
    func `a protection space is an origin and a realm`() throws {
        let challenge = try HTTP.Authentication.Challenge(scheme: .basic, realm: "simple")
        let space = HTTP.Authentication.Protection.Space(origin: "https://example.org", challenge: challenge)
        #expect(space == .init(origin: "https://example.org", realm: "simple"))
        #expect(space != .init(origin: "https://example.org", realm: "apps"))
        #expect(space != .init(origin: "http://example.org", realm: "simple"))
        #expect(HTTP.Authentication.Protection.Space(origin: "https://example.org").realm == nil)
    }
}

#if Coder
    extension `HTTP.Authentication Section 11 Tests` {
        static let example = #"Basic realm="simple", Newauth realm="apps", type=1, title="Login to \"apps\"""#

        @Test(.tags(.`section 11.6.1`, .`section 11.7.1`, .`rule Proxy-Authenticate`, .`rule WWW-Authenticate`))
        func `a field value holds several challenges`() throws {
            let challenges = try #require(HTTP.Authentication.Challenge.parse(list: Self.example))
            #expect(
                challenges == [
                    try .init(scheme: .basic, realm: "simple"),
                    .init(
                        scheme: "Newauth",
                        parameters: try .init(["realm": "apps", "type": "1", "title": #"Login to "apps""#])
                    ),
                ]
            )
            var buffer: [Byte] = []
            try HTTP.Authentication.Challenge.List.coder.serialize(challenges, into: &buffer)
            #expect(String(decoding: buffer.map(\.bitPattern), as: UTF8.self) == Self.example)
        }

        @Test(
            .tags(.`section 11.6.1`, .`section 11.7.1`, .`rule Proxy-Authenticate`, .`rule WWW-Authenticate`),
            arguments: [
                ("Negotiate YWJj/ZA==, Basic", ["Negotiate YWJj/ZA==", "Basic"]),
                ("Basic, Bearer", ["Basic", "Bearer"]),
                (", Basic , , realm=a , ,Bearer,", [#"Basic realm="a""#, "Bearer"]),
                ("Basic realm=a,Bearer abc=", [#"Basic realm="a""#, "Bearer abc="]),
                ("", []),
            ]
        )
        func `a list skips empty elements and tells a parameter from a new challenge`(
            _ value: String,
            _ expected: [String]
        ) {
            #expect(HTTP.Authentication.Challenge.parse(list: value)?.map(\.headerValue) == expected)
        }

        @Test(
            .tags(.`section 11.6.1`, .`section 11.7.1`, .`rule Proxy-Authenticate`, .`rule WWW-Authenticate`),
            arguments: [
                "Basic realm=a b",
                "Basic realm=a, realm=b",
                "Basic, realm=a",
                "Basic @",
                "Negotiate abc==, x=y",
                "Basic realm=a, x=",
                "Basic realm=\"a",
            ]
        )
        func `a malformed list is refused`(_ value: String) {
            #expect(HTTP.Authentication.Challenge.parse(list: value) == nil)
        }

        @Test(.tags(.`rule BWS`))
        func `bad white space around the equals sign is removed`() throws {
            let challenge = try #require(HTTP.Authentication.Challenge.parse("Basic realm \t=  \"x\""))
            #expect(challenge.headerValue == #"Basic realm="x""#)
        }

        @Test(.tags(.`section 11.2`, .`rule auth-param`, .`rule token68`))
        func `names are matched without case when read and a repeated name is refused`() {
            #expect(HTTP.Authentication.Challenge.parse(#"Basic Realm="x""#)?.realm == "x")
            #expect(HTTP.Authentication.Challenge.parse("Basic realm=a, REALM=b") == nil)
            #expect(HTTP.Authentication.Credentials.parse("Digest a=1, A=2") == nil)
        }

        @Test(.tags(.`section 11.3`, .`rule challenge`))
        func `token68 is read in challenges and credentials`() {
            #expect(HTTP.Authentication.Challenge.parse("Negotiate YWJj/ZA==")?.token68?.rawValue == "YWJj/ZA==")
            #expect(HTTP.Authentication.Credentials.parse("Negotiate YWJj/ZA==")?.token68?.rawValue == "YWJj/ZA==")
            #expect(HTTP.Authentication.Challenge.parse("Basic realm=x")?.token68 == nil)
        }

        @Test(.tags(.`section 11.4`, .`section 11.6.2`, .`section 11.7.2`, .`rule Authorization`, .`rule Proxy-Authorization`, .`rule credentials`))
        func `credentials are read as a scheme with parameters`() {
            let credentials = HTTP.Authentication.Credentials.parse(#"Digest username="Mufasa", uri="/dir/index.html""#)
            #expect(credentials?.parameters["username"] == "Mufasa")
            #expect(credentials?.parameters["uri"] == "/dir/index.html")
            #expect(HTTP.Authentication.Credentials.parse("Basic a b") == nil)
        }

        @Test(.tags(.`section 11.2`, .`section 11.6.3`, .`section 11.7.3`, .`rule Authentication-Info`, .`rule Proxy-Authentication-Info`, .`rule auth-param`, .`rule token68`))
        func `authentication information is a list of parameters`() throws {
            let value = #"nextnonce="abc", qop=auth, rspauth="6629fae49393a05397450978507c4ef1""#
            let parameters = try #require(HTTP.Authentication.Parameters.parse(value))
            #expect(parameters["nextnonce"] == "abc")
            #expect(parameters["qop"] == "auth")
            var buffer: [Byte] = []
            try HTTP.Authentication.Parameters.coder.serialize(parameters, into: &buffer)
            var input = buffer[...]
            #expect(try HTTP.Authentication.Parameters.coder.parse(&input) == parameters)
            #expect(HTTP.Authentication.Parameters.parse("")?.isEmpty == true)
            #expect(HTTP.Authentication.Parameters.parse("qop") == nil)
        }
    }
#endif
