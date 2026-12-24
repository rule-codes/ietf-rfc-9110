extension IETF.RFC.`9110` {

    @frozen public enum Negotiation {}
}

extension IETF.RFC.`9110`.Negotiation {

    public static func selectMediaType(
        from available: [IETF.RFC.`9110`.MediaType],
        preferences: [MediaTypePreference]
    ) -> IETF.RFC.`9110`.MediaType? {
        var best: (mediaType: IETF.RFC.`9110`.MediaType, quality: QualityValue)?
        for availableType in available {
            guard let quality = Self.quality(of: availableType, in: preferences), quality > .zero else {
                continue
            }
            if best.map({ quality > $0.quality }) ?? true {
                best = (availableType, quality)
            }
        }
        return best?.mediaType
    }

    public static func selectMediaTypes(
        from available: [IETF.RFC.`9110`.MediaType],
        preferences: [MediaTypePreference]
    ) -> [IETF.RFC.`9110`.MediaType] {
        var results: [IETF.RFC.`9110`.MediaType] = []

        for availableType in available {
            guard let quality = Self.quality(of: availableType, in: preferences), quality > .zero else {
                continue
            }
            var position = results.endIndex
            while position > results.startIndex,
                let previous = Self.quality(of: results[position - 1], in: preferences),
                previous < quality
            {
                position -= 1
            }
            results.insert(availableType, at: position)
        }

        return results
    }

    private static func quality(
        of mediaType: IETF.RFC.`9110`.MediaType,
        in preferences: [MediaTypePreference]
    ) -> QualityValue? {
        guard !preferences.isEmpty else { return .default }
        var best: (specificity: Int, quality: QualityValue)?
        for preference in preferences where preference.range.contains(mediaType) {
            let candidate = (specificity: preference.range.specificity, quality: preference.quality)
            if best.map({ candidate > $0 }) ?? true {
                best = candidate
            }
        }
        return best?.quality
    }
}
