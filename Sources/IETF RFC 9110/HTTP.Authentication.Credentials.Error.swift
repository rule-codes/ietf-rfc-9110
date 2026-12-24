extension IETF.RFC.`9110`.Authentication.Credentials {
    @frozen public enum Error: Swift::Error, Hashable {
        case invalidToken68(IETF.RFC.`9110`.Authentication.Token68.Error)
        case usernameContainsColon
    }
}
