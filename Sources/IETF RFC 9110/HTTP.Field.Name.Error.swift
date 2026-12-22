extension IETF.RFC.`9110`.Field.Name {
    @frozen public enum Error: Swift::Error, Equatable {
        case empty
        case invalidCharacter(UInt8)
    }
}

extension IETF.RFC.`9110`.Field.Name.Error: Swift.Hashable {}
