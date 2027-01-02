extension IETF.RFC.`9110`.Date {

    @frozen public enum Error: Swift.Error, Hashable {
        case text
        case year
    }
}
