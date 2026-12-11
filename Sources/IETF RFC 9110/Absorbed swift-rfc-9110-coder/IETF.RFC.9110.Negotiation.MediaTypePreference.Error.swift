#if Coder
    extension IETF.RFC.`9110`.Negotiation.MediaTypePreference {

        @frozen public enum Error: Swift::Error, Equatable {
            case mediaType(IETF.RFC.`9110`.MediaType.Error)
            case weight(IETF.RFC.`9110`.Negotiation.QualityValue.Error)
        }
    }
#endif
