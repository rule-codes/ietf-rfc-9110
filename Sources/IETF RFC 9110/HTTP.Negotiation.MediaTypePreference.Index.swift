extension IETF.RFC.`9110`.Negotiation.MediaTypePreference {

    struct Index {

        private var ranges: [Range: Weights] = [:]

        init?(_ preferences: [IETF.RFC.`9110`.Negotiation.MediaTypePreference], offers: Int) {
            guard Swift.min(preferences.count, offers) > 8 else { return nil }
            for preference in preferences {
                let range = Range(type: preference.range.type, subtype: preference.range.subtype)
                guard preference.range.parameters.isEmpty else {
                    ranges[range, default: .init()].parameterised.append(preference)
                    continue
                }
                if ranges[range]?.bare.map({ preference.quality > $0 }) ?? true {
                    ranges[range, default: .init()].bare = preference.quality
                }
            }
        }
    }
}

extension IETF.RFC.`9110`.Negotiation.MediaTypePreference.Index {

    private struct Range: Hashable {

        let type: IETF.RFC.`6838`.MediaType.Name?

        let subtype: IETF.RFC.`6838`.MediaType.Name?
    }

    private struct Weights {

        var bare: IETF.RFC.`9110`.Negotiation.QualityValue?

        var parameterised: [IETF.RFC.`9110`.Negotiation.MediaTypePreference] = []
    }

    func quality(of mediaType: IETF.RFC.`9110`.MediaType) -> IETF.RFC.`9110`.Negotiation.QualityValue? {
        var best: (specificity: Int, quality: IETF.RFC.`9110`.Negotiation.QualityValue)?
        func weigh(_ range: IETF.RFC.`9110`.MediaRange, _ quality: IETF.RFC.`9110`.Negotiation.QualityValue) {
            let candidate = (specificity: range.specificity, quality: quality)
            if best.map({ candidate > $0 }) ?? true { best = candidate }
        }
        for type in [mediaType.type, nil] {
            for subtype in [mediaType.subtype, nil] {
                guard let weights = ranges[Range(type: type, subtype: subtype)] else { continue }
                if let bare = weights.bare {
                    weigh(.init(__unchecked: (), type: type, subtype: subtype), bare)
                }
                for preference in weights.parameterised where preference.range.contains(mediaType) {
                    weigh(preference.range, preference.quality)
                }
            }
        }
        return best?.quality
    }
}
