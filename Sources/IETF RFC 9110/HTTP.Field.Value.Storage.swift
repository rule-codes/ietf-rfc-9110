public import Byte

extension IETF.RFC.`9110`.Field.Value {
    @frozen @usableFromInline enum Storage: Sendable {
        case text(String)
        case octets([Byte])
    }
}
