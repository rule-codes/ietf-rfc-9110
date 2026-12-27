public import IETF_RFC_3986

extension IETF.RFC.`9110`.Content {

    @frozen public enum Identity: Hashable {
        case absent
        case target
        case transformed
        case part
        case asserted(IETF.RFC.`3986`.URI)
        case unidentified
    }
}

extension IETF.RFC.`9110`.Content.Identity {

    public init(requestHeaders headers: IETF.RFC.`9110`.Message.Headers, target: IETF.RFC.`3986`.URI) {
        guard let location = Self.location(in: headers, target: target) else {
            self = .unidentified
            return
        }
        self = .asserted(location)
    }

    public init(
        responseTo method: IETF.RFC.`9110`.Method,
        target: IETF.RFC.`3986`.URI,
        status: IETF.RFC.`9110`.Status,
        headers: IETF.RFC.`9110`.Message.Headers
    ) {
        if method == .head || status == .noContent || status == .notModified || status.isInformational
            || (method == .connect && status.isSuccessful)
        {
            self = .absent
        } else if method == .get, status == .ok {
            self = .target
        } else if method == .get, status == .nonAuthoritativeInformation {
            self = .transformed
        } else if method == .get, status == .partialContent {
            self = .part
        } else if let location = Self.location(in: headers, target: target) {
            self = location.normalized() == target.normalized() ? .target : .asserted(location)
        } else {
            self = .unidentified
        }
    }

    private static func location(
        in headers: IETF.RFC.`9110`.Message.Headers,
        target: IETF.RFC.`3986`.URI
    ) -> IETF.RFC.`3986`.URI? {
        guard let value = headers[.contentLocation].first,
            let location = IETF.RFC.`9110`.Content.Location(value)
        else { return nil }
        do throws(IETF.RFC.`3986`.Error) {
            return try location.resolved(against: target)
        } catch {
            return nil
        }
    }
}
