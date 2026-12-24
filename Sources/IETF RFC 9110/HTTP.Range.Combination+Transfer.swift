import Byte
import Cardinal

extension IETF.RFC.`9110`.Range.Combination {

    public init?(_ transfers: [IETF.RFC.`9110`.Range.Transfer]) {
        guard let validator = transfers.first?.validator, Self.isStrong(validator) else { return nil }
        var length: Cardinal?
        var segments: [(positions: ClosedRange<Cardinal>, bytes: [Byte])] = []
        for transfer in transfers {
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
            Self.merge((positions, transfer.bytes), into: &segments)
        }
        if let length, let reach = segments.last?.positions.upperBound, reach >= length { return nil }

        if let length, segments.count == 1, segments[0].positions.lowerBound == .zero,
            segments[0].positions.upperBound == length.subtract.saturating(.one)
        {
            self = .complete(segments[0].bytes)
            return
        }
        var result: [IETF.RFC.`9110`.Range.Transfer] = []
        for segment in segments {
            guard let range = IETF.RFC.`9110`.Range.Content(positions: segment.positions, completeLength: length)
            else { return nil }
            result.append(.init(validator: validator, range: range, bytes: segment.bytes))
        }
        self = .partial(result)
    }

    private static func merge(
        _ newer: (positions: ClosedRange<Cardinal>, bytes: [Byte]),
        into segments: inout [(positions: ClosedRange<Cardinal>, bytes: [Byte])]
    ) {
        var joined = newer
        var apart: [(positions: ClosedRange<Cardinal>, bytes: [Byte])] = []
        for held in segments {
            guard held.positions.lowerBound <= joined.positions.upperBound.add.saturating(.one),
                joined.positions.lowerBound <= held.positions.upperBound.add.saturating(.one)
            else {
                apart.append(held)
                continue
            }
            var bytes = joined.bytes
            if held.positions.lowerBound < joined.positions.lowerBound {
                let before = joined.positions.lowerBound.subtract.saturating(held.positions.lowerBound)
                bytes.insert(contentsOf: held.bytes.prefix(Int(clamping: before)), at: bytes.startIndex)
            }
            if held.positions.upperBound > joined.positions.upperBound {
                let after = held.positions.upperBound.subtract.saturating(joined.positions.upperBound)
                bytes.append(contentsOf: held.bytes.suffix(Int(clamping: after)))
            }
            let lower = min(held.positions.lowerBound, joined.positions.lowerBound)
            let upper = max(held.positions.upperBound, joined.positions.upperBound)
            joined = (lower...upper, bytes)
        }
        apart.append(joined)
        segments = apart.sorted { $0.positions.lowerBound < $1.positions.lowerBound }
    }

    private static func isStrong(_ validator: IETF.RFC.`9110`.Representation.Validator) -> Bool {
        switch validator {
        case .entityTag(let tag): !tag.isWeak
        case .lastModified: false
        }
    }
}
