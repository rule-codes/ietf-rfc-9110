extension IETF.RFC.`9110`.Authentication.Parameters {
    @frozen public enum Error: Swift::Error, Hashable {
        case invalidName(IETF.RFC.`9110`.Token.Error)
        case invalidValueCharacter(UInt8)
        case repeated(IETF.RFC.`9110`.Token)
    }
}
