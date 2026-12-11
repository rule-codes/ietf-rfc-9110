import Byte
public import IETF_RFC_9110

extension IETF.RFC.`9110`.Status.Reason {

    public static var preconditionRequired: Self { Self(ascii: "Precondition Required") }

    public static var tooManyRequests: Self { Self(ascii: "Too Many Requests") }

    public static var requestHeaderFieldsTooLarge: Self { Self(ascii: "Request Header Fields Too Large") }

    public static var networkAuthenticationRequired: Self { Self(ascii: "Network Authentication Required") }
}

extension IETF.RFC.`9110`.Status.Reason {
    fileprivate init(ascii phrase: String) {
        self.init(phrase.utf8.map(Byte.init(bitPattern:)))
    }
}
