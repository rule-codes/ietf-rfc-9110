extension IETF.RFC.`9110`.Range {

    @frozen public enum Answer: Hashable {
        case ignore
        case partial([Content])
        case unsatisfiable(Content)
    }
}
