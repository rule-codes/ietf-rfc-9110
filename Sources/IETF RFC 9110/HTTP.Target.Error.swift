public import IETF_RFC_3986

extension IETF.RFC.`9110`.Target {

    @frozen public enum Error: Swift::Error, Equatable {

        case empty

        case path(IETF.RFC.`3986`.URI.Path.Error)

        case query(IETF.RFC.`3986`.URI.Query.Error)

        case resource(IETF.RFC.`3986`.Error)

        case relative(String)
    }
}

extension IETF.RFC.`9110`.Target.Error: Swift.Hashable {}
