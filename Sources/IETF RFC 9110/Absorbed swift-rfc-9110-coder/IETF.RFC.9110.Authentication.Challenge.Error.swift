#if Coder
    extension IETF.RFC.`9110`.Authentication.Challenge {

        @frozen public enum Error: Swift::Error, Equatable {
            case expectedScheme(IETF.RFC.`9110`.Token.Error)
            case expectedParameters
            case invalidParameter(IETF.RFC.`9110`.Parameter.Error)
        }
    }

    extension IETF.RFC.`9110`.Authentication.Challenge.Error: Swift.Hashable {}
#endif
