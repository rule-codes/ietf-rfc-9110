extension IETF.RFC.`9110`.Precondition {

    @frozen public enum Extent: Equatable, Hashable {
        case whole
        case ranges
    }
}
