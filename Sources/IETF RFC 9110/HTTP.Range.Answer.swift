extension IETF.RFC.`9110`.Range {

    @frozen public enum Answer: Hashable, Sendable {
        case ignore
        case partial([Content])
        case unsatisfiable(Content)
    }
}
