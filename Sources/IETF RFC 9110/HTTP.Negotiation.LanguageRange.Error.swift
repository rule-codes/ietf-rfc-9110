extension IETF.RFC.`9110`.Negotiation.LanguageRange {

    @frozen public enum Error: Swift::Error, Equatable {
        case empty
        case invalid(String)
    }
}

extension IETF.RFC.`9110`.Negotiation.LanguageRange.Error: Swift.Hashable {}
