public import Byte

extension IETF.RFC.`9110`.Range {

    @frozen public enum Combination: Hashable, Sendable {
        case complete([Byte])
        case partial([Transfer])
    }
}
