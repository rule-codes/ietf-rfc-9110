public import IETF_RFC_9110

extension IETF.RFC.`9110`.Status {

    /// 428 Precondition Required (RFC 6585, Section 3).
    public static var preconditionRequired: Self { Self(428) }

    /// 429 Too Many Requests (RFC 6585, Section 4).
    public static var tooManyRequests: Self { Self(429) }

    /// 431 Request Header Fields Too Large (RFC 6585, Section 5).
    public static var requestHeaderFieldsTooLarge: Self { Self(431) }

    /// 511 Network Authentication Required (RFC 6585, Section 6).
    public static var networkAuthenticationRequired: Self { Self(511) }
}
