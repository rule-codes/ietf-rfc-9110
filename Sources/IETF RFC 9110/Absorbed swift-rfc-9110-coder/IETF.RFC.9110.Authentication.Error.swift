#if Coder
    extension IETF.RFC.`9110`.Authentication {

        @frozen public enum Error: Swift::Error, Hashable {
            case expectedScheme(IETF.RFC.`9110`.Token.Error)
            case expectedEnd
            case invalidValue(IETF.RFC.`9110`.Parameter.Error)
            case invalidParameters(IETF.RFC.`9110`.Authentication.Parameters.Error)
            case unwritable(IETF.RFC.`9110`.Token.Error)
        }
    }
#endif
