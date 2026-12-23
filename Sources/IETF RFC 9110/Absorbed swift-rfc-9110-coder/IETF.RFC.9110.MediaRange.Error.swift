#if Coder
    public import IETF_RFC_6838

    extension IETF.RFC.`9110`.MediaRange {

        @frozen public enum Error: Swift::Error, Equatable {
            case expectedType(IETF.RFC.`9110`.Token.Error)
            case expectedSlash
            case expectedSubtype(IETF.RFC.`9110`.Token.Error)
            case invalidParameter(IETF.RFC.`9110`.Parameter.Error)
            case invalidName(IETF.RFC.`6838`.MediaType.Name.Error)
            case wildcard
        }
    }

    extension IETF.RFC.`9110`.MediaRange.Error: Swift.Hashable {}
#endif
