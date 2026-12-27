public import IETF_RFC_3986

extension IETF.RFC.`9110`.Content {

    @frozen public struct Location: Hashable {

        public let reference: IETF.RFC.`3986`.URI

        public init?(_ reference: IETF.RFC.`3986`.URI) {
            guard reference.fragment == nil, reference.isUsableInHTTP else { return nil }
            self.reference = reference
        }
    }
}

extension IETF.RFC.`9110`.Content.Location {

    public init?(_ value: IETF.RFC.`9110`.Field.Value) {
        guard let reference = IETF.RFC.`3986`.URI(field: value) else { return nil }
        self.init(reference)
    }

    public func resolved(against target: IETF.RFC.`3986`.URI) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        try target.resolve(reference)
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(contentLocation: IETF.RFC.`9110`.Content.Location) {
        self.init(unchecked: contentLocation.reference.value)
    }
}
