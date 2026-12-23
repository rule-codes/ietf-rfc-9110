public import IETF_RFC
public import IETF_RFC_9110

extension IETF.RFC {
    @frozen public enum `8470` {}
}

extension IETF.RFC.`8470` {

    public static var statuses: [IETF.RFC.`9110`.Status] {
        [.tooEarly]
    }

    public static func reason(
        for status: IETF.RFC.`9110`.Status
    ) -> IETF.RFC.`9110`.Status.Reason? {
        status == .tooEarly ? .tooEarly : nil
    }
}
