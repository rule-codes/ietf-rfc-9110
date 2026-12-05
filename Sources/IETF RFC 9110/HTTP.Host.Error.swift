public import IETF_RFC_3986

extension IETF.RFC.`9110`.Host {

    public enum Error: Swift::Error, Sendable, Equatable {

        /// The field value is empty, as RFC 9110 section 7.2 allows only when the target URI has no authority.
        case empty

        /// The value carries user information, which a `Host` field never does.
        case userinfo(String)

        /// The value carries a path, query or fragment after the authority.
        case path(String)

        /// The host is not an IP literal, IPv4 address or registered name.
        case host(String, underlying: IETF.RFC.`3986`.URI.Host.Error)

        /// The port is not a decimal number from 0 to 65535.
        case port(String)

        /// The value does not have the shape `uri-host [ ":" port ]`, such as an unterminated `[`.
        case invalid(String)
    }
}
