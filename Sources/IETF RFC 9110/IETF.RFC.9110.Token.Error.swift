extension IETF.RFC.`9110`.Token {
    @frozen public enum Error: Swift::Error, Equatable {
        case empty
        case invalidCharacter(UInt8)
    }
}

extension IETF.RFC.`9110`.Token.Error: Swift.Hashable {}
