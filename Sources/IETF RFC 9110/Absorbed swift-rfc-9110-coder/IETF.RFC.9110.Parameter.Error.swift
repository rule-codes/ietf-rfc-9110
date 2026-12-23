#if Coder
    extension IETF.RFC.`9110`.Parameter {

        @frozen public enum Error: Swift::Error, Equatable {
            case expectedPrefix
            case expectedName(IETF.RFC.`9110`.Token.Error)
            case invalidTokenValue(IETF.RFC.`9110`.Token.Error)
            case expectedEquals
            case invalidValue(IETF.RFC.`9110`.QuotedString.Error)
        }
    }

    extension IETF.RFC.`9110`.Parameter.Error: Swift.Hashable {}
#endif
