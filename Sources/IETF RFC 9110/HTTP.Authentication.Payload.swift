extension IETF.RFC.`9110`.Authentication {

    @frozen public enum Payload: Hashable, Sendable {
        case token68(Token68)
        case parameters(Parameters)
    }
}

extension IETF.RFC.`9110`.Authentication.Payload {

    public static var empty: Self { .parameters(.init()) }

    public var token68: IETF.RFC.`9110`.Authentication.Token68? {
        guard case .token68(let token68) = self else { return nil }
        return token68
    }

    public var parameters: IETF.RFC.`9110`.Authentication.Parameters {
        guard case .parameters(let parameters) = self else { return .init() }
        return parameters
    }

    func headerValue(after scheme: IETF.RFC.`9110`.Authentication.Scheme) -> String {
        switch self {
        case .token68(let token68): "\(scheme.name) \(token68.description)"
        case .parameters(let parameters): parameters.isEmpty ? scheme.name : "\(scheme.name) \(parameters.headerValue)"
        }
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`9110`.Authentication.Payload: Codable {}
#endif
