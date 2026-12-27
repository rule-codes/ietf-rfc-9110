public import Byte

extension IETF.RFC.`9110`.Range {

    @frozen public enum Combination: Hashable {
        case complete([Byte], headers: IETF.RFC.`9110`.Message.Headers = [])
        case partial([Transfer], headers: IETF.RFC.`9110`.Message.Headers = [])
    }
}
