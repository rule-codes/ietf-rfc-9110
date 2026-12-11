#if Coder
    public import Coder

    extension IETF.RFC.`9110`.Field.Value.List {

        @frozen public enum Error: Swift::Error {
            case element(Element.Failure)
            case delimiter
        }
    }

    extension IETF.RFC.`9110`.Field.Value.List.Error: Equatable where Element.Failure: Equatable {}
#endif
