#if Coder
    extension IETF.RFC.`9110`.Negotiation.Weight {

        @frozen public enum Error: Swift::Error, Equatable {
            case expectedWeight
            case quality(IETF.RFC.`9110`.Negotiation.QualityValue.Error)
        }
    }

    extension IETF.RFC.`9110`.Negotiation.Weight.Error: Swift.Hashable {}
#endif
