import IETF_RFC_3986
import Testing

@testable import IETF_RFC_9110

@Suite
struct `HTTP.Host Tests` {

    @Test(.tags(.`section 7.2`, .`rule Host`))
    func `A registered name with no port`() throws {
        let host = try HTTP.Host("Example.COM")
        #expect(host.host == .registeredName("example.com"))
        #expect(host.port == nil)
        #expect(host.authority.userinfo == nil)
        #expect(host.authority.host == host.host)
    }

    @Test(.tags(.`section 7.2`, .`rule Host`))
    func `A registered name with a port`() throws {
        let host = try HTTP.Host("example.com:8080")
        #expect(host.host == .registeredName("example.com"))
        #expect(host.port == 8080)
        #expect(host.authority.port == 8080)
    }

    @Test
    func `An IPv4 address with a port`() throws {
        let host = try HTTP.Host("127.0.0.1:80")
        #expect(host.host.ipv4Address != nil)
        #expect(host.port == .http)
    }

    @Test
    func `An IPv6 literal in brackets`() throws {
        let host = try HTTP.Host("[::1]")
        #expect(host.host.ipv6Address != nil)
        #expect(host.host.isLoopback)
        #expect(host.port == nil)
    }

    @Test(.tags(.`section 7.2`, .`rule Host`))
    func `An IPv6 literal in brackets with a port`() throws {
        let host = try HTTP.Host("[2001:db8::1]:8443")
        #expect(host.host.ipv6Address != nil)
        #expect(host.port == 8443)
    }

    @Test
    func `A colon with no digits gives no port`() throws {
        let host = try HTTP.Host("example.com:")
        #expect(host.port == nil)
    }

    @Test
    func `An empty value is refused`() {
        #expect(throws: HTTP.Host.Error.empty) { try HTTP.Host("") }
    }

    @Test(.tags(.`section 7.2`, .`rule Host`))
    func `User information is refused`() {
        #expect(throws: HTTP.Host.Error.userinfo("user@example.com")) { try HTTP.Host("user@example.com") }
        #expect(throws: HTTP.Host.Error.userinfo("u:p@example.com:80")) { try HTTP.Host("u:p@example.com:80") }
    }

    @Test(.tags(.`section 7.2`, .`rule Host`), arguments: ["example.com/", "example.com/a", "example.com:80/a", "example.com?q", "example.com#f"])
    func `A path, query or fragment is refused`(_ value: String) {
        #expect(throws: HTTP.Host.Error.path(value)) { try HTTP.Host(value) }
    }

    @Test(arguments: ["example.com:http", "example.com:+80", "example.com:65536", "example.com:-1"])
    func `A port that is not a decimal number from 0 to 65535 is refused`(_ value: String) {
        #expect(throws: HTTP.Host.Error.port(value)) { try HTTP.Host(value) }
    }

    @Test(arguments: ["[::1", "[::1]x", "[::1]8080"])
    func `A malformed IP literal is refused`(_ value: String) {
        #expect(throws: HTTP.Host.Error.invalid(value)) { try HTTP.Host(value) }
    }

    @Test(arguments: ["[not-an-address]", "exa mple.com", ":8080", "a:b:c"])
    func `A host that is not a valid RFC 3986 host is refused`(_ value: String) {
        #expect {
            try HTTP.Host(value)
        } throws: { error in
            guard case .host = error as? HTTP.Host.Error else { return false }
            return true
        }
    }
}

extension `HTTP.Host Tests` {
    @Test(arguments: ["a.example/x", "a.example?x", "a.example#x"])
    func `a host with a path, query or fragment is refused`(_ value: String) {
        #expect(throws: HTTP.Host.Error.self) { try HTTP.Host(value) }
    }
}
