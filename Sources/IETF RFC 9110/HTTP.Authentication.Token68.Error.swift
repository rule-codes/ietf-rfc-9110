extension IETF.RFC.`9110`.Authentication.Token68 {
    @frozen public enum Error: Swift::Error, Hashable {
        case empty
        case invalidCharacter(UInt8)
    }
}
