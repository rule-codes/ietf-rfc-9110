extension IETF.RFC.`9110`.Authentication {

    @frozen public struct Challenge: Hashable, Sendable {

        public let scheme: Scheme

        public var payload: Payload

        public init(scheme: Scheme, payload: Payload = .empty) {
            self.scheme = scheme
            self.payload = payload
        }
    }
}

extension IETF.RFC.`9110`.Authentication.Challenge {

    public init(scheme: IETF.RFC.`9110`.Authentication.Scheme, parameters: IETF.RFC.`9110`.Authentication.Parameters) {
        self.init(scheme: scheme, payload: .parameters(parameters))
    }

    public init(scheme: IETF.RFC.`9110`.Authentication.Scheme, token68: IETF.RFC.`9110`.Authentication.Token68) {
        self.init(scheme: scheme, payload: .token68(token68))
    }

    public init(
        scheme: IETF.RFC.`9110`.Authentication.Scheme,
        realm: String
    ) throws(IETF.RFC.`9110`.Authentication.Parameters.Error) {
        self.init(scheme: scheme, parameters: try .init(["realm": realm]))
    }

    public var parameters: IETF.RFC.`9110`.Authentication.Parameters {
        payload.parameters
    }

    public var token68: IETF.RFC.`9110`.Authentication.Token68? {
        payload.token68
    }

    public var realm: String? {
        parameters["realm"]
    }

    public var headerValue: String {
        payload.headerValue(after: scheme)
    }

    public static func headerValue(of challenges: some Swift.Sequence<Self>) -> String {
        challenges.map(\.headerValue).joined(separator: ", ")
    }
}

extension IETF.RFC.`9110`.Authentication.Challenge: CustomStringConvertible {
    public var description: String {
        headerValue
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`9110`.Authentication.Challenge: Codable {}
#endif
