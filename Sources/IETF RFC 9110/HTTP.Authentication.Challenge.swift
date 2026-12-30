import Byte

extension IETF.RFC.`9110`.Authentication {

    @frozen public struct Challenge: Hashable {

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
        String(decoding: written, as: UTF8.self)
    }

    var written: [Byte] {
        payload.written(after: scheme)
    }

    public static func headerValue(of challenges: some Swift.Sequence<Self>) -> String {
        String(decoding: written(of: challenges), as: UTF8.self)
    }

    static func written(of challenges: some Swift.Sequence<Self>) -> [Byte] {
        [Byte](challenges.map { $0.written }.joined(separator: [Byte](utf8: ", ")))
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
