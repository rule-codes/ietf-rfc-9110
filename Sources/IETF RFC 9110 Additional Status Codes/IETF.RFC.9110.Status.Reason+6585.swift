import Byte
public import IETF_RFC_9110

extension IETF.RFC.`9110`.Status.Reason {

    public static let preconditionRequired = Self(ascii: "Precondition Required")

    public static let tooManyRequests = Self(ascii: "Too Many Requests")

    public static let requestHeaderFieldsTooLarge = Self(ascii: "Request Header Fields Too Large")

    public static let networkAuthenticationRequired = Self(ascii: "Network Authentication Required")
}

extension IETF.RFC.`9110`.Status.Reason {
    fileprivate init(ascii phrase: String) {
        self.init(phrase.utf8.map(Byte.init(bitPattern:)))
    }
}
