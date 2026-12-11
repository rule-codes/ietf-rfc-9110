public import IETF_RFC_5322

extension IETF.RFC.`9110`.Representation {

    @frozen public enum Validator: Sendable, Equatable {
        case entityTag(EntityTag)
        case lastModified(IETF.RFC.`5322`.DateTime)
    }
}
