extension IETF.RFC.`9110`.Negotiation {

    @frozen public struct MediaTypePreference: Equatable {

        public let range: IETF.RFC.`9110`.MediaRange

        public let quality: QualityValue

        public init(range: IETF.RFC.`9110`.MediaRange, quality: QualityValue = .default) {
            self.range = range
            self.quality = quality
        }

    }
}

extension IETF.RFC.`9110`.Negotiation.MediaTypePreference: CustomStringConvertible {
    public var description: String {
        guard quality != .default else {
            return range.description
        }
        return "\(range);q=\(quality)"
    }
}

extension IETF.RFC.`9110`.Negotiation.MediaTypePreference: Swift.Hashable {}
