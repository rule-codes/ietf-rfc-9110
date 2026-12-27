import Byte
import Cardinal

extension IETF.RFC.`9110`.Range.Combination {

    public init?(_ transfers: [IETF.RFC.`9110`.Range.Transfer]) {
        guard let validator = transfers.first?.validator, Self.isStrong(validator) else { return nil }
        var length: Cardinal?
        var segments: [(lower: Cardinal, upper: Cardinal, bytes: [Byte])] = []
        for transfer in transfers {
            guard transfer.status == .ok || transfer.status == .partialContent else { return nil }
            guard transfer.validator == validator, transfer.range.unit == .bytes,
                let positions = transfer.range.positions,
                !transfer.bytes.isEmpty,
                positions.upperBound.subtract.saturating(positions.lowerBound).add.saturating(.one)
                    == Cardinal(UInt(transfer.bytes.count))
            else { return nil }
            if let complete = transfer.range.completeLength {
                guard length == nil || length == complete else { return nil }
                length = complete
            }
            Self.merge((positions.lowerBound, positions.upperBound, transfer.bytes), into: &segments)
        }
        if let length, segments.count == 1, let whole = segments.first, whole.lower == .zero,
            whole.upper == length.subtract.saturating(.one)
        {
            var headers = Self.headers(of: transfers)
            headers.remove(.contentLength)
            headers.append(.init(name: .contentLength, value: .init(unchecked: "\(whole.bytes.count)")))
            self = .complete(whole.bytes, headers: headers)
            return
        }
        var result: [IETF.RFC.`9110`.Range.Transfer] = []
        for (lower, upper, bytes) in segments {
            guard lower <= upper,
                let range = IETF.RFC.`9110`.Range.Content(positions: lower...upper, completeLength: length)
            else { return nil }
            result.append(.init(validator: validator, range: range, bytes: bytes))
        }
        var headers = Self.headers(of: transfers)
        if Self.source(of: transfers)?.status == .partialContent { headers.remove(.contentLength) }
        self = .partial(result, headers: headers)
    }

    private static func source(of transfers: [IETF.RFC.`9110`.Range.Transfer]) -> IETF.RFC.`9110`.Range.Transfer? {
        guard let newest = transfers.last, newest.status != .ok else { return transfers.last }
        let stored = transfers.dropLast()
        return stored.last(where: { $0.status == .ok }) ?? stored.last ?? newest
    }

    private static func headers(of transfers: [IETF.RFC.`9110`.Range.Transfer]) -> IETF.RFC.`9110`.Message.Headers {
        guard let newest = transfers.last, let source = source(of: transfers) else { return [] }
        var headers = source.headers
        if newest.status == .partialContent, source.status == .partialContent {
            for field in newest.headers where field.name != .contentRange {
                headers.remove(field.name)
            }
            for field in newest.headers where field.name != .contentRange {
                headers.append(field)
            }
        }
        headers.remove(.contentRange)
        return headers
    }

    private static func merge(
        _ newer: (lower: Cardinal, upper: Cardinal, bytes: [Byte]),
        into segments: inout [(lower: Cardinal, upper: Cardinal, bytes: [Byte])]
    ) {
        var joined = newer
        var apart: [(lower: Cardinal, upper: Cardinal, bytes: [Byte])] = []
        for held in segments {
            guard held.lower <= joined.upper.add.saturating(.one),
                joined.lower <= held.upper.add.saturating(.one)
            else {
                apart.append(held)
                continue
            }
            var bytes = joined.bytes
            if held.lower < joined.lower {
                let before = joined.lower.subtract.saturating(held.lower)
                bytes = held.bytes.prefix(max(0, Int(clamping: before))) + bytes
            }
            if held.upper > joined.upper {
                let after = held.upper.subtract.saturating(joined.upper)
                bytes.append(contentsOf: held.bytes.suffix(max(0, Int(clamping: after))))
            }
            joined = (min(held.lower, joined.lower), max(held.upper, joined.upper), bytes)
        }
        apart.append(joined)
        segments = apart.sorted { $0.lower < $1.lower }
    }

    private static func isStrong(_ validator: IETF.RFC.`9110`.Representation.Validator) -> Bool {
        switch validator {
        case .entityTag(let tag): !tag.isWeak
        case .lastModified: false
        }
    }
}
