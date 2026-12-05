import Byte
public import IETF_RFC_9110

extension IETF.RFC.`9110`.Status.Reason {

    /// "Precondition Required", the reason phrase of 428.
    public static var preconditionRequired: Self { Self(ascii: "Precondition Required") }

    /// "Too Many Requests", the reason phrase of 429.
    public static var tooManyRequests: Self { Self(ascii: "Too Many Requests") }

    /// "Request Header Fields Too Large", the reason phrase of 431.
    public static var requestHeaderFieldsTooLarge: Self { Self(ascii: "Request Header Fields Too Large") }

    /// "Network Authentication Required", the reason phrase of 511.
    public static var networkAuthenticationRequired: Self { Self(ascii: "Network Authentication Required") }
}

extension IETF.RFC.`9110`.Status.Reason {
    fileprivate init(ascii phrase: String) {
        self.init(phrase.utf8.map(Byte.init(bitPattern:)))
    }
}
