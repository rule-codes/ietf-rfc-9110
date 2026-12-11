#if Coder
    extension IETF.RFC.`9110`.Negotiation.Weight {

        @frozen public enum Error: Swift::Error, Equatable {
            case expectedWeight
            case quality(IETF.RFC.`9110`.Negotiation.QualityValue.Error)
        }
    }
#endif
