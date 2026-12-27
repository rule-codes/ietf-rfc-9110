import Byte

extension IETF.RFC.`9110`.Authentication {

    @frozen public enum Payload: Hashable {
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

    func written(after scheme: IETF.RFC.`9110`.Authentication.Scheme) -> [Byte] {
        switch self {
        case .token68(let token68): [Byte](utf8: "\(scheme.name) \(token68.description)")

        case .parameters(let parameters):
            parameters.isEmpty ? [Byte](utf8: scheme.name) : [Byte](utf8: "\(scheme.name) ") + parameters.written
        }
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`9110`.Authentication.Payload: Codable {}
#endif
