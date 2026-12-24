public import IETF_RFC_3986

extension IETF.RFC.`9110` {

    @frozen public struct Referer: Hashable {

        public let reference: IETF.RFC.`3986`.URI

        public init(_ reference: IETF.RFC.`3986`.URI) {
            var text = Substring(reference.value)
            if let mark = text.firstIndex(of: "#") {
                text = text[..<mark]
            }
            if reference.userinfo != nil, let slash = text.firstIndex(of: "/"), let at = text.firstIndex(of: "@") {
                text.removeSubrange(text.index(slash, offsetBy: 2)...at)
            }
            self.reference = IETF.RFC.`3986`.URI(unchecked: String(text))
        }
    }
}

extension IETF.RFC.`9110`.Referer {

    public init?(_ value: IETF.RFC.`9110`.Field.Value) {
        guard let reference = IETF.RFC.`3986`.URI(field: value), reference.fragment == nil else { return nil }
        self.init(reference)
    }

    public func resolved(against target: IETF.RFC.`3986`.URI) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        try target.resolve(reference)
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(referer: IETF.RFC.`9110`.Referer) {
        self.init(unchecked: referer.reference.value)
    }
}
