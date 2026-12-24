extension IETF.RFC.`9110`.Precondition {

    @frozen public enum Tags: Equatable, Hashable {
        case any
        case listed([IETF.RFC.`9110`.Representation.Validator.EntityTag])
    }
}
