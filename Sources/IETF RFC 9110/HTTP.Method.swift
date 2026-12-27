extension IETF.RFC.`9110` {

    @frozen public struct Method: Hashable, RawRepresentable {

        public let rawValue: String

        public let isSafe: Bool

        public let isIdempotent: Bool

        public let isCacheable: Bool

        public init(
            _ token: IETF.RFC.`9110`.Token,
            isSafe: Bool,
            isIdempotent: Bool,
            isCacheable: Bool
        ) {
            self.rawValue = token.rawValue
            self.isSafe = isSafe
            self.isIdempotent = isIdempotent
            self.isCacheable = isCacheable
        }

        public init?(rawValue: String) {
            guard Self.isToken(rawValue) else { return nil }
            self.init(token: IETF.RFC.`9110`.Token(unchecked: rawValue))
        }

        public init(token: IETF.RFC.`9110`.Token) {
            switch token.rawValue {
            case "GET":
                self = .get

            case "HEAD":
                self = .head

            case "POST":
                self = .post

            case "PUT":
                self = .put

            case "DELETE":
                self = .delete

            case "CONNECT":
                self = .connect

            case "OPTIONS":
                self = .options

            case "TRACE":
                self = .trace

            case "PATCH":
                self = .patch

            default:

                self.init(token, isSafe: false, isIdempotent: false, isCacheable: false)
            }
        }

    }
}

extension IETF.RFC.`9110`.Method {

    private static func isToken(_ text: String) -> Bool {
        !text.isEmpty && text.utf8.allSatisfy(IETF.RFC.`9110`.Token.isTchar)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {

        lhs.rawValue == rhs.rawValue && lhs.isSafe == rhs.isSafe
            && lhs.isIdempotent == rhs.isIdempotent && lhs.isCacheable == rhs.isCacheable
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(rawValue)
        hasher.combine(isSafe)
        hasher.combine(isIdempotent)
        hasher.combine(isCacheable)
    }

}

extension IETF.RFC.`9110`.Method {

    public static var get: Self {
        Self(IETF.RFC.`9110`.Token(unchecked: "GET"), isSafe: true, isIdempotent: true, isCacheable: true)
    }

    public static var head: Self {
        Self(IETF.RFC.`9110`.Token(unchecked: "HEAD"), isSafe: true, isIdempotent: true, isCacheable: true)
    }

    public static var post: Self {
        Self(IETF.RFC.`9110`.Token(unchecked: "POST"), isSafe: false, isIdempotent: false, isCacheable: true)
    }

    public static var put: Self {
        Self(IETF.RFC.`9110`.Token(unchecked: "PUT"), isSafe: false, isIdempotent: true, isCacheable: false)
    }

    public static var delete: Self {
        Self(IETF.RFC.`9110`.Token(unchecked: "DELETE"), isSafe: false, isIdempotent: true, isCacheable: false)
    }

    public static var connect: Self {
        Self(
            IETF.RFC.`9110`.Token(unchecked: "CONNECT"),
            isSafe: false,
            isIdempotent: false,
            isCacheable: false
        )
    }

    public static var options: Self {
        Self(
            IETF.RFC.`9110`.Token(unchecked: "OPTIONS"),
            isSafe: true,
            isIdempotent: true,
            isCacheable: false
        )
    }

    public static var trace: Self {
        Self(IETF.RFC.`9110`.Token(unchecked: "TRACE"), isSafe: true, isIdempotent: true, isCacheable: false)
    }

    public static var patch: Self {
        Self(IETF.RFC.`9110`.Token(unchecked: "PATCH"), isSafe: false, isIdempotent: false, isCacheable: false)
    }
}

extension IETF.RFC.`9110`.Method: CustomStringConvertible {
    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`9110`.Method: LosslessStringConvertible {

    public init?(_ description: String) {
        self.init(rawValue: description)
    }
}

extension IETF.RFC.`9110`.Method: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        precondition(Self.isToken(value), "a method is a token")
        self.init(IETF.RFC.`9110`.Token(unchecked: value), isSafe: false, isIdempotent: false, isCacheable: false)
        if let registered = Self.allCases.first(where: { $0.description == value }) { self = registered }
    }
}

extension IETF.RFC.`9110`.Method: CaseIterable {

    public static var allCases: [IETF.RFC.`9110`.Method] {
        [.get, .head, .post, .put, .delete, .connect, .options, .trace, .patch]
    }
}
