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
