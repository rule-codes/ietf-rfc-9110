public import IETF_RFC_5322

extension IETF.RFC.`9110`.Representation.Validator {

    @frozen public enum Strength: Equatable, Hashable {
        case weak
        case strong
    }
}

extension IETF.RFC.`9110`.Representation.Validator.Strength {

    public init(lastModified: IETF.RFC.`5322`.DateTime, date: IETF.RFC.`5322`.DateTime) {
        self = date > lastModified ? .strong : .weak
    }
}
