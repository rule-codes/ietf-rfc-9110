extension IETF.RFC.`9110`.Version {
    @frozen public enum Error: Swift::Error, Equatable {
        case invalid(UInt)
    }
}
