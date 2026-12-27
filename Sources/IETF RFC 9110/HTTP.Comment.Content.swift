public import Byte

extension IETF.RFC.`9110`.Comment {

    @frozen public indirect enum Content: Hashable {
        case text(String)
        case octets([Byte])
        case comment(IETF.RFC.`9110`.Comment)
    }
}

extension IETF.RFC.`9110`.Comment.Content: Swift.Sendable {}
