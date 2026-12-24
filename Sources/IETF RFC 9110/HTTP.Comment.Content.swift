extension IETF.RFC.`9110`.Comment {

    @frozen public indirect enum Content: Hashable {
        case text(String)
        case comment(IETF.RFC.`9110`.Comment)
    }
}
