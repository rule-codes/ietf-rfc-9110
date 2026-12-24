extension IETF.RFC.`9110`.Authentication.Protection {

    @frozen public struct Space<Origin: Hashable>: Hashable {

        public let origin: Origin

        public let realm: String?

        public init(origin: Origin, realm: String? = nil) {
            self.origin = origin
            self.realm = realm
        }
    }
}

extension IETF.RFC.`9110`.Authentication.Protection.Space {

    public init(origin: Origin, challenge: IETF.RFC.`9110`.Authentication.Challenge) {
        self.init(origin: origin, realm: challenge.realm)
    }
}

extension IETF.RFC.`9110`.Authentication.Protection.Space: Sendable where Origin: Sendable {}
