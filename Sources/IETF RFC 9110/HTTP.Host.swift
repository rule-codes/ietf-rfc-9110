import Byte
public import IETF_RFC_3986

extension IETF.RFC.`9110` {

    @frozen public struct Host: Equatable, Hashable {

        public let host: IETF.RFC.`3986`.URI.Host

        public let port: IETF.RFC.`3986`.URI.Port?

        public init(host: IETF.RFC.`3986`.URI.Host, port: IETF.RFC.`3986`.URI.Port? = nil) {
            self.host = host
            self.port = port
        }
    }
}

extension IETF.RFC.`9110`.Host {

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
            hostText = Substring(value)
            portText = nil
        }

        let host: IETF.RFC.`3986`.URI.Host
        do throws(IETF.RFC.`3986`.URI.Host.Error) {
            host = try IETF.RFC.`3986`.URI.Host(hostText)
        } catch {
            throw .host(value, underlying: error)
        }
        guard host != .registeredName("") else {
            throw .host(value, underlying: .invalidRegisteredName(value, reason: "a Host field names a host"))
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

    public var authority: IETF.RFC.`3986`.URI.Authority {
        IETF.RFC.`3986`.URI.Authority(host: host, port: port)
    }
}
