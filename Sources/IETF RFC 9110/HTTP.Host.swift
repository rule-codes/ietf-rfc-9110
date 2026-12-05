import Byte
public import IETF_RFC_3986

extension IETF.RFC.`9110` {

    /// A `Host` field value from RFC 9110 section 7.2: `uri-host [ ":" port ]`, the RFC 3986 authority of the target URI without user information.
    public struct Host: Sendable, Equatable, Hashable {

        public let host: IETF.RFC.`3986`.URI.Host

        public let port: IETF.RFC.`3986`.URI.Port?

        public init(host: IETF.RFC.`3986`.URI.Host, port: IETF.RFC.`3986`.URI.Port? = nil) {
            self.host = host
            self.port = port
        }
    }
}

extension IETF.RFC.`9110`.Host {

    /// The host and port a `Host` field value names, such as `example.com`, `example.com:8080` or `[::1]:8080`.
    ///
    /// The value is refused when it is empty, carries user information (`user@example.com`), or carries a path, query or fragment (`example.com/a`).
    /// A `:` with no digits after it, which RFC 3986 section 6.2.3 makes the same as no port, gives no port.
    public init(_ value: some StringProtocol) throws(Error) {
        let value = String(value)
        guard !value.isEmpty else { throw .empty }
        guard !value.contains("@") else { throw .userinfo(value) }
        guard !value.contains(where: { $0 == "/" || $0 == "?" || $0 == "#" }) else { throw .path(value) }

        let hostText: Substring
        let portText: Substring?
        if value.hasPrefix("[") {
            guard let close = value.firstIndex(of: "]") else { throw .invalid(value) }
            hostText = value[...close]
            let rest = value[value.index(after: close)...]
            if rest.isEmpty {
                portText = nil
            } else if rest.first == ":" {
                portText = rest.dropFirst()
            } else {
                throw .invalid(value)
            }
        } else if let colon = value.lastIndex(of: ":") {
            hostText = value[..<colon]
            portText = value[value.index(after: colon)...]
        } else {
            hostText = value[...]
            portText = nil
        }

        let host: IETF.RFC.`3986`.URI.Host
        do throws(IETF.RFC.`3986`.URI.Host.Error) {
            host = try IETF.RFC.`3986`.URI.Host(hostText)
        } catch {
            throw .host(value, underlying: error)
        }

        let port: IETF.RFC.`3986`.URI.Port?
        if let portText, !portText.isEmpty {
            do throws(IETF.RFC.`3986`.URI.Port.Error) {
                port = try IETF.RFC.`3986`.URI.Port(ascii: portText.utf8.map { Byte(bitPattern: $0) })
            } catch {
                throw .port(value)
            }
        } else {
            port = nil
        }

        self.init(host: host, port: port)
    }
}

extension IETF.RFC.`9110`.Host {

    /// The RFC 3986 authority this value names, with no user information.
    public var authority: IETF.RFC.`3986`.URI.Authority {
        IETF.RFC.`3986`.URI.Authority(host: host, port: port)
    }
}
