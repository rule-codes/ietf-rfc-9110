extension IETF.RFC.`9110`.Negotiation {

    public struct LanguagePreference: Sendable, Equatable {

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

    /// The offered language an `Accept-Language` field prefers most, by RFC 9110 section 12.5.4 and the basic filtering of RFC 4647 section 3.3.1.
    ///
    /// A range matches a tag when it equals the tag, or equals the tag's first subtags followed by `-`, without regard to case: `en` matches `en-GB`, and `*` matches every tag.
    /// Each offered language takes the quality of the most specific range that matches it, so `en;q=0, en-GB` excludes `en-US` but accepts `en-GB`.
    /// A quality of `0` excludes the language. Among equal qualities, the range listed first in the field wins, and among languages that match the same range, the one offered first wins.
    /// With no preferences, as when the field is absent, every language is acceptable and the first one offered is the result.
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

    /// The offered language an `Accept-Language` field prefers most, when a range also falls back to its shorter prefixes, as in the lookup of RFC 4647 section 3.4.
    ///
    /// Every match of `best(of:accepting:)` holds here too. In addition, a range falls back to an offered tag that equals the range's first subtags: `nl-BE` falls back to `nl`.
    /// The tag takes the range's quality and its position in the field. On equal quality and position, a tag the range matches without truncation wins, then the tag with more subtags, so `nl-BE` prefers an offered `nl-BE` to an offered `nl`.
    /// A range that matches the tag without truncation sets the tag's quality before any fallback, so `nl-BE, nl;q=0` excludes `nl`. A named range that falls back sets it before `*`.
    /// A range with a quality of `0` does not fall back: `nl-BE;q=0` does not exclude `nl`. A truncation does not stop at a single-character subtag: `de-x-private` falls back to `de`, not to `de-x`.
    /// A fallback gives only the exact shorter tag: `nl-BE` does not fall back to `nl-NL`.
    /// `*` ranks after every named range, and with no preferences the first language offered is the result.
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

    /// Whether the match `lhs` ranks before `rhs` in `lookup(of:accepting:)`: by higher quality, then earlier position of the range in the field, then fewer subtags that the range lost to reach the tag.
    static func precedes(
        _ lhs: (quality: IETF.RFC.`9110`.Negotiation.QualityValue, position: Int, truncation: Int),
        _ rhs: (quality: IETF.RFC.`9110`.Negotiation.QualityValue, position: Int, truncation: Int)
    ) -> Bool {
        if lhs.quality != rhs.quality { return lhs.quality > rhs.quality }
        if lhs.position != rhs.position { return lhs.position < rhs.position }
        return lhs.truncation < rhs.truncation
    }

    /// The preference that ranks `tag` in `lookup(of:accepting:)`: the basic-filtering match if a named range gives one, else the best fallback of a named range, else `*`.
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
        if let last = tag.split(separator: "-", omittingEmptySubsequences: false).last, last.count > 1 {
            for (index, preference) in preferences.enumerated() where preference.quality > .zero {
                let range = preference.language.value.lowercased()
                guard range.hasPrefix(tag) else { continue }
                let rest = range.dropFirst(tag.count)
                guard rest.first == "-" else { continue }
                let match = (quality: preference.quality, position: index, truncation: rest.split(separator: "-").count)
                if fallback.map({ Self.precedes(match, $0) }) ?? true {
                    fallback = match
                }
            }
        }
        if let fallback { return fallback }
        return direct.map { ($0.quality, $0.position, 0) }
    }

    /// The most specific preference whose range matches `tag`, with its position in the field; `*` ranks after every named range.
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
