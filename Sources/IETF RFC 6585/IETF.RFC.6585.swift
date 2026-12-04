public import IETF_RFC
public import IETF_RFC_9110

extension IETF.RFC {
    /// RFC 6585: Additional HTTP Status Codes.
    public enum `6585` {}
}

extension IETF.RFC.`6585` {

    /// The four status codes RFC 6585 defines, in code order.
    public static var statuses: [IETF.RFC.`9110`.Status] {
        [
            .preconditionRequired,
            .tooManyRequests,
            .requestHeaderFieldsTooLarge,
            .networkAuthenticationRequired,
        ]
    }

    /// The reason phrase RFC 6585 gives `status`, or `nil` when RFC 6585 does not define it.
    public static func reason(
        for status: IETF.RFC.`9110`.Status
    ) -> IETF.RFC.`9110`.Status.Reason? {
        switch status.code {
        case 428: .preconditionRequired
        case 429: .tooManyRequests
        case 431: .requestHeaderFieldsTooLarge
        case 511: .networkAuthenticationRequired
        default: nil
        }
    }

    /// Whether RFC 6585 lets a response with `status` carry a `Retry-After` header field.
    ///
    /// Only 429 Too Many Requests does (Section 4). For other codes, RFC 6585 makes no rule.
    public static func permitsRetryAfter(_ status: IETF.RFC.`9110`.Status) -> Bool {
        status == .tooManyRequests
    }

    /// Whether RFC 6585 forbids a cache to store a response with `status`.
    ///
    /// Responses with 428, 429, 431 and 511 must not be stored by a cache (Sections 3, 4, 5 and 6).
    /// For other codes, RFC 6585 makes no rule.
    public static func forbidsStorage(of status: IETF.RFC.`9110`.Status) -> Bool {
        statuses.contains(status)
    }
}
