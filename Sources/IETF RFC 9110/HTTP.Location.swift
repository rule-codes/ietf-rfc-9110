public import IETF_RFC_3986

extension IETF.RFC.`9110` {

    @frozen public struct Location: Hashable {

        public let reference: IETF.RFC.`3986`.URI

        public init(_ reference: IETF.RFC.`3986`.URI) {
            self.reference = reference
        }
    }
}

extension IETF.RFC.`9110`.Location {

    public init?(_ value: IETF.RFC.`9110`.Field.Value) {
        guard let reference = IETF.RFC.`3986`.URI(field: value), reference.isUsableInHTTP else { return nil }
        self.init(reference)
    }

    public func resolved(
        against original: IETF.RFC.`3986`.URI,
        status: IETF.RFC.`9110`.Status
    ) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        let resolved = try original.resolve(reference)
        guard status.isRedirection, reference.fragment == nil, let fragment = original.fragment else { return resolved }
        return try IETF.RFC.`3986`.URI("\(resolved.value)#\(fragment.description)")
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(location: IETF.RFC.`9110`.Location) {
        let reference = location.reference
        self.init(unchecked: (reference.isHTTP || reference.isRelative ? reference.withoutUserinfo : reference).value)
    }
}
