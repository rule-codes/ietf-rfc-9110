extension IETF.RFC.`9110`.Range.Policy {

    @frozen public enum Excess: Hashable, Sendable {
        case ignore
        case refuse
    }
}
