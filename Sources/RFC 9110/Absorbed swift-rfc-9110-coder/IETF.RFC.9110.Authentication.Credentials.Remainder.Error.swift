#if Coder
    import Byte
    import Coder
    import Cursor
    import Either
    import Pair
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.Authentication.Credentials.Remainder {

        enum Error: Swift::Error, Equatable {
            case empty
        }
    }
#endif
