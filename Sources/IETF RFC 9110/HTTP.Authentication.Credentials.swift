import Byte
import CPU
import IETF_RFC_4648

extension IETF.RFC.`9110`.Authentication {

    @frozen public struct Credentials: Hashable {

        public let scheme: Scheme

        public var payload: Payload

        public init(scheme: Scheme, payload: Payload = .empty) {
            self.scheme = scheme
            self.payload = payload
        }
    }
}

extension IETF.RFC.`9110`.Authentication.Credentials {

    public init(scheme: IETF.RFC.`9110`.Authentication.Scheme, parameters: IETF.RFC.`9110`.Authentication.Parameters) {
        self.init(scheme: scheme, payload: .parameters(parameters))
    }

    public init(scheme: IETF.RFC.`9110`.Authentication.Scheme, token68: IETF.RFC.`9110`.Authentication.Token68) {
        self.init(scheme: scheme, payload: .token68(token68))
    }

    public var parameters: IETF.RFC.`9110`.Authentication.Parameters {
        payload.parameters
    }

    public var token68: IETF.RFC.`9110`.Authentication.Token68? {
        payload.token68
    }

    public var headerValue: String {
        String(decoding: written, as: UTF8.self)
    }

    var written: [Byte] {
        payload.written(after: scheme)
    }
}

extension IETF.RFC.`9110`.Authentication.Credentials: CustomStringConvertible {
    public var description: String {
        headerValue
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`9110`.Authentication.Credentials: Codable {}
#endif

extension IETF.RFC.`9110`.Authentication.Credentials {

    public static func basic(
        username: String,
        password: String
    ) throws(Error) -> IETF.RFC.`9110`.Authentication.Credentials {
        guard !username.contains(":") else { throw .usernameContainsColon }
        let combined = "\(username):\(password)"
        let bytes: [Byte] = [Byte](utf8: combined)
        unsafe CPU.Secret.mark(bytes.span.bytes)
        let encoded = bytes.base64.encoded()
        return Self(scheme: .basic, token68: .init(unchecked: encoded))
    }

    public static func bearer(_ token: String) throws(Error) -> IETF.RFC.`9110`.Authentication.Credentials {
        do throws(IETF.RFC.`9110`.Authentication.Token68.Error) {
            return Self(scheme: .bearer, token68: try .init(token))
        } catch {
            throw .invalidToken68(error)
        }
    }
}
