public import Cardinal

extension IETF.RFC.`9110`.Range {

    @frozen public enum Spec: Hashable {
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
        guard length > .zero else { return nil }
        let end = length.subtract.saturating(.one)
        let first: Cardinal
        let last: Cardinal
        switch self {
        case .int(let range): (first, last) = (range.first, min(range.last ?? end, end))
        case .suffix(let suffix): (first, last) = (length.subtract.saturating(suffix), end)
        case .other: return nil
        }
        guard first <= last else { return nil }
        return first...last
    }
}
