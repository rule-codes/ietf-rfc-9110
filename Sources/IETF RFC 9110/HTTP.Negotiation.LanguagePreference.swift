extension IETF.RFC.`9110`.Negotiation {

    @frozen public struct LanguagePreference: Equatable {

        public let language: LanguageRange

        public let quality: QualityValue

        public init(language: LanguageRange, quality: QualityValue = .default) {
            self.language = language
            self.quality = quality
        }

    }
}

extension IETF.RFC.`9110`.Negotiation.LanguagePreference: CustomStringConvertible {
    public var description: String {
        guard quality != .default else {
            return language.value
        }
        return "\(language.value);q=\(quality)"
    }
}

extension IETF.RFC.`9110`.Negotiation.LanguagePreference {

    public static func best(
        of offered: [IETF.RFC.`9110`.Representation.Language],
        accepting preferences: [Self]
    ) -> IETF.RFC.`9110`.Representation.Language? {
        guard !preferences.isEmpty else { return offered.first }
        var best: (language: IETF.RFC.`9110`.Representation.Language, quality: IETF.RFC.`9110`.Negotiation.QualityValue, position: Int)?

        for language in offered {
            guard let match = Self.match(for: language.tag, in: preferences) else { continue }
            guard match.quality > .zero else { continue }
            guard let current = best else {
                best = (language, match.quality, match.position)
                continue
            }
            if match.quality > current.quality || (match.quality == current.quality && match.position < current.position) {
                best = (language, match.quality, match.position)
            }
        }
        return best?.language
    }

    public static func lookup(
        of offered: [IETF.RFC.`9110`.Representation.Language],
        accepting preferences: [Self]
    ) -> IETF.RFC.`9110`.Representation.Language? {
        guard !preferences.isEmpty else { return offered.first }
        var best: (language: IETF.RFC.`9110`.Representation.Language, match: (quality: IETF.RFC.`9110`.Negotiation.QualityValue, position: Int, truncation: Int))?

        for language in offered {
            guard let match = Self.lookupMatch(for: language.tag, in: preferences) else { continue }
            guard match.quality > .zero else { continue }
            if best.map({ Self.precedes(match, $0.match) }) ?? true {
                best = (language, match)
            }
        }
        return best?.language
    }

    static func precedes(
        _ lhs: (quality: IETF.RFC.`9110`.Negotiation.QualityValue, position: Int, truncation: Int),
        _ rhs: (quality: IETF.RFC.`9110`.Negotiation.QualityValue, position: Int, truncation: Int)
    ) -> Bool {
        if lhs.quality != rhs.quality { return lhs.quality > rhs.quality }
        if lhs.position != rhs.position { return lhs.position < rhs.position }
        return lhs.truncation < rhs.truncation
    }

    static func lookupMatch(
        for tag: String,
        in preferences: [Self]
    ) -> (quality: IETF.RFC.`9110`.Negotiation.QualityValue, position: Int, truncation: Int)? {
        let direct = Self.match(for: tag, in: preferences)
        if let direct, direct.position < preferences.count {
            return (direct.quality, direct.position, 0)
        }

        let tag = tag.lowercased()
        var fallback: (quality: IETF.RFC.`9110`.Negotiation.QualityValue, position: Int, truncation: Int)?
        let last = tag.lastIndex(of: "-").map { tag[tag.index(after: $0)...] } ?? Substring(tag)
        if last.count > 1 {
            for (index, preference) in preferences.enumerated() where preference.quality > .zero {
                let range = preference.language.value.lowercased()
                guard range.hasPrefix(tag) else { continue }
                let rest = range.dropFirst(tag.count)
                guard rest.first == "-" else { continue }
                let match = (quality: preference.quality, position: index, truncation: Self.subtagCount(of: rest))
                if fallback.map({ Self.precedes(match, $0) }) ?? true {
                    fallback = match
                }
            }
        }
        if let fallback { return fallback }
        return direct.map { ($0.quality, $0.position, 0) }
    }

    static func subtagCount(of text: Substring) -> Int {
        var count = 0
        var inSubtag = false
        for character in text {
            if character == "-" {
                inSubtag = false
            } else if !inSubtag {
                inSubtag = true
                count += 1
            }
        }
        return count
    }

    static func match(
        for tag: String,
        in preferences: [Self]
    ) -> (quality: IETF.RFC.`9110`.Negotiation.QualityValue, position: Int)? {
        let tag = tag.lowercased()
        var best: (quality: IETF.RFC.`9110`.Negotiation.QualityValue, position: Int, specificity: Int)?
        for (index, preference) in preferences.enumerated() {
            let range = preference.language.value.lowercased()
            let specificity: Int
            let position: Int
            if range == "*" {
                specificity = 0
                position = preferences.count + index
            } else if tag == range || (tag.hasPrefix(range) && tag.dropFirst(range.count).first == "-") {
                specificity = range.count
                position = index
            } else {
                continue
            }
            if best.map({ specificity > $0.specificity }) ?? true {
                best = (preference.quality, position, specificity)
            }
        }
        return best.map { ($0.quality, $0.position) }
    }
}

extension IETF.RFC.`9110`.Negotiation.LanguagePreference: Swift.Hashable {}
