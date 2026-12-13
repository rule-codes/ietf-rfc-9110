public import IETF_RFC_9110

extension IETF.RFC.`9110`.Status {

    public static var preconditionRequired: Self { Self(428) }

    public static var tooManyRequests: Self { Self(429) }

    public static var requestHeaderFieldsTooLarge: Self { Self(431) }

    public static var networkAuthenticationRequired: Self { Self(511) }
}
