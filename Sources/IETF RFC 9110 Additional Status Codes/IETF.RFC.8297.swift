public import IETF_RFC
public import IETF_RFC_9110

extension IETF.RFC {
    @frozen public enum `8297` {}
}

extension IETF.RFC.`8297` {

    public static var statuses: [IETF.RFC.`9110`.Status] {
        [.earlyHints]
    }

    public static func reason(
        for status: IETF.RFC.`9110`.Status
    ) -> IETF.RFC.`9110`.Status.Reason? {
        status == .earlyHints ? .earlyHints : nil
    }
}
