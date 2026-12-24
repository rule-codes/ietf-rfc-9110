#if Coder
    public import Byte

    extension IETF.RFC.`9110`.QuotedString {

        @frozen public enum Error: Swift::Error, Equatable {
            case expectedOpenQuote
            case unexpectedEndOfInput
            case invalidEscapeSequence
            case invalidCharacter(Byte)
            case invalidEncoding
        }
    }

    extension IETF.RFC.`9110`.QuotedString.Error: Swift.Hashable {}
#endif
