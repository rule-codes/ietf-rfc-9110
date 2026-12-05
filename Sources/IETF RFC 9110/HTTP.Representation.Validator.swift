public import IETF_RFC_5322

extension IETF.RFC.`9110`.Representation {

    public enum Validator: Sendable, Equatable {
        case entityTag(EntityTag)
        case lastModified(IETF.RFC.`5322`.DateTime)
    }
}

extension IETF.RFC.`9110`.Representation.Validator {

    @available(*, deprecated, message: "rewrite: IETF.RFC.`5322`.DateTime")
    public typealias LastModified = IETF.RFC.`5322`.DateTime
}
