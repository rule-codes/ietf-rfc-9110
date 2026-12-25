extension IETF.RFC.`9110`.Content.Length {

    @frozen public enum Error: Swift.Error, Equatable {
        case invalid(String)
        case conflicting([String])
        case excessive(String)
    }
}

extension IETF.RFC.`9110`.Content.Length.Error: Swift.Hashable {}
