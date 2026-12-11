public import IETF_RFC
public import IETF_RFC_9110

extension IETF.RFC {
    @frozen public enum `6585` {}
}

extension IETF.RFC.`6585` {

    public static var statuses: [IETF.RFC.`9110`.Status] {
        [
            .preconditionRequired,
            .tooManyRequests,
            .requestHeaderFieldsTooLarge,
            .networkAuthenticationRequired,
        ]
    }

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

    public static func permitsRetryAfter(_ status: IETF.RFC.`9110`.Status) -> Bool {
        status == .tooManyRequests
    }

    public static func forbidsStorage(of status: IETF.RFC.`9110`.Status) -> Bool {
        statuses.contains(status)
    }
}
