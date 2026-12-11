#if Coder
    public import Coder

    extension IETF.RFC.`9110`.Negotiation.Weighted {

        @frozen public enum Error: Swift::Error {
            case value(Value.Failure)
            case weight(IETF.RFC.`9110`.Negotiation.Weight.Error)
        }
    }

    extension IETF.RFC.`9110`.Negotiation.Weighted.Error: Equatable where Value.Failure: Equatable {}
#endif
