public import IETF_RFC_3986

extension IETF.RFC.`9110`.Host {

    @frozen public enum Error: Swift::Error, Equatable {

        case empty

        case userinfo(String)

        case path(String)

        case host(String, underlying: IETF.RFC.`3986`.URI.Host.Error)

        case port(String)

        case invalid(String)
    }
}

extension IETF.RFC.`9110`.Host.Error: Swift.Hashable {}
