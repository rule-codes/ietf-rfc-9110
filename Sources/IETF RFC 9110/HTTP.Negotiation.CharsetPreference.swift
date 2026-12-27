extension IETF.RFC.`9110`.Negotiation {

    @frozen public struct CharsetPreference: Equatable {

        public let charset: String

        public let quality: QualityValue

        public init(charset: String, quality: QualityValue = .default) {
            self.charset = charset.lowercased()
            self.quality = quality
        }

    }
}

extension IETF.RFC.`9110`.Negotiation.CharsetPreference: CustomStringConvertible {
    public var description: String {
        guard quality != .default else {
            return charset
        }
        return "\(charset);q=\(quality)"
    }
}

extension IETF.RFC.`9110`.Negotiation.CharsetPreference: Swift.Hashable {}

extension IETF.RFC.`9110`.Negotiation.CharsetPreference {

    public static func best(of offered: [String], accepting preferences: [Self]?) -> String? {
        guard let preferences else { return offered.first }
        let qualities = Dictionary(preferences.map { ($0.charset, $0.quality) }, uniquingKeysWith: { first, _ in first })
        let wildcard = qualities["*"] ?? .zero
        var best: (charset: String, quality: IETF.RFC.`9110`.Negotiation.QualityValue)?
        for charset in offered {
            let quality = qualities[charset.lowercased()] ?? wildcard
            guard quality > best?.quality ?? .zero else { continue }
            best = (charset, quality)
        }
        return best?.charset
    }
}
