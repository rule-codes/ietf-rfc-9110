#if Coder
    extension IETF.RFC.`9110`.Negotiation.MediaTypePreference {

        @frozen public enum Error: Swift::Error, Equatable {
            case range(IETF.RFC.`9110`.MediaRange.Error)
            case weight(IETF.RFC.`9110`.Negotiation.QualityValue.Error)
        }
    }

    extension IETF.RFC.`9110`.Negotiation.MediaTypePreference.Error: Swift.Hashable {}
#endif
