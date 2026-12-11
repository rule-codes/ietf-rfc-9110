#if Coder
    extension IETF.RFC.`9110`.Field.Value.Delimiter {

        @frozen public enum Error: Swift::Error, Equatable {
            case expectedComma
        }
    }
#endif
