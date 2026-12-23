#if Coder
    extension IETF.RFC.`9110`.Representation.Validator.EntityTag {

        @frozen public enum Error: Swift::Error, Equatable {
            case expectedOpaqueTag(IETF.RFC.`9110`.QuotedString.Error)
        }
    }

    extension IETF.RFC.`9110`.Representation.Validator.EntityTag.Error: Swift.Hashable {}
#endif
