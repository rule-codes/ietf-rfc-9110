extension IETF.RFC.`9110`.Precondition {

    @frozen public enum Outcome: Equatable, Hashable {
        case proceed
        case ignoringRange
        case notModified
        case failed
    }
}
