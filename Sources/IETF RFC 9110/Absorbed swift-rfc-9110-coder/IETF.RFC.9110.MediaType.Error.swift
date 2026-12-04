#if Coder
    extension IETF.RFC.`9110`.MediaType {

        public enum Error: Swift::Error, Equatable {
            case expectedType(IETF.RFC.`9110`.Token.Error)
            case expectedSlash
            case expectedSubtype(IETF.RFC.`9110`.Token.Error)
            case invalidParameter(IETF.RFC.`9110`.Parameter.Error)
        }
    }
#endif
