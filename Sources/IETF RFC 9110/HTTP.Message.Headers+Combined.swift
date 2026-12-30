import Byte

extension IETF.RFC.`9110`.Message.Headers {

    public func combined(_ name: IETF.RFC.`9110`.Field.Name) -> IETF.RFC.`9110`.Field.Value? {
        let values = self[name]
        guard let first = values.first else { return nil }
        guard values.count > 1 else { return first }
        guard name != .setCookie else { return nil }
        let separator = [Byte](utf8: ", ")
        return IETF.RFC.`9110`.Field.Value(unchecked: Array(values.map { $0.bytes }.joined(separator: separator)))
    }
}
