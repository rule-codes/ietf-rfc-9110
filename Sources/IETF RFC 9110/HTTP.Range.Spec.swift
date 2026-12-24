public import Cardinal

extension IETF.RFC.`9110`.Range {

    @frozen public enum Spec: Hashable, Sendable {
        case int(IntRange)
        case suffix(length: Cardinal)
        case other(Other)
    }
}

extension IETF.RFC.`9110`.Range.Spec {

    public var isOther: Bool {
        switch self {
        case .int, .suffix: false
        case .other: true
        }
    }

    public func isSatisfiable(length: Cardinal) -> Bool {
        switch self {
        case .int(let range): range.first < length
        case .suffix(let suffix): suffix > .zero
        case .other: false
        }
    }

    public func positions(length: Cardinal) -> ClosedRange<Cardinal>? {
        guard length > .zero, isSatisfiable(length: length) else { return nil }
        let end = length.subtract.saturating(.one)
        switch self {
        case .int(let range): return range.first...min(range.last ?? end, end)
        case .suffix(let suffix): return length.subtract.saturating(suffix)...end
        case .other: return nil
        }
    }
}
