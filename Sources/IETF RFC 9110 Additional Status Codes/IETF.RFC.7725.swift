public import IETF_RFC
public import IETF_RFC_9110

extension IETF.RFC {
    @frozen public enum `7725` {}
}

extension IETF.RFC.`7725` {

    public static var statuses: [IETF.RFC.`9110`.Status] {
        [.unavailableForLegalReasons]
    }

    public static func reason(
        for status: IETF.RFC.`9110`.Status
    ) -> IETF.RFC.`9110`.Status.Reason? {
        status == .unavailableForLegalReasons ? .unavailableForLegalReasons : nil
    }
}
