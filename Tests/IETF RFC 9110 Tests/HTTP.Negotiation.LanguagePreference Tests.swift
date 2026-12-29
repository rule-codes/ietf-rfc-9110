import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Negotiation.LanguagePreference Tests` {
    static let tags = [
        "", "-x", "*", "*-x", "en", "EN-gb", "en-GB-oed", "en-US", "eng", "nl", "nl-BE", "nl-", "nl--be", "zh",
        "zh-Hant", "zh-Hant-TW", "de", "de-x", "de-x-private", "x", "fr-CA", "n",
    ]

    @Test(arguments: 0..<1000)
    func `a long list gives the choice that comparing two offers at a time gives`(_ seed: Int) {
        var state = UInt64(seed)
        func next(_ bound: Int) -> Int {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((state >> 33) % UInt64(bound))
        }
        let preferences = (0..<(9 + next(8))).map { _ in
            HTTP.Negotiation.LanguagePreference(
                language: .init(unchecked: Self.tags[next(Self.tags.count)]),
                quality: HTTP.Negotiation.QualityValue([0, 500, 1000][next(3)]) ?? .default
            )
        }
        let offered = (0..<(9 + next(8))).map { _ in HTTP.Representation.Language(Self.tags[next(Self.tags.count)]) }

        var best: HTTP.Representation.Language?
        var lookup: HTTP.Representation.Language?
        for language in offered {
            best = HTTP.Negotiation.LanguagePreference.best(of: [best, language].compactMap { $0 }, accepting: preferences)
            lookup = HTTP.Negotiation.LanguagePreference.lookup(of: [lookup, language].compactMap { $0 }, accepting: preferences)
        }

        #expect(HTTP.Negotiation.LanguagePreference.best(of: offered, accepting: preferences) == best, "\(offered) \(preferences)")
        #expect(HTTP.Negotiation.LanguagePreference.lookup(of: offered, accepting: preferences) == lookup, "\(offered) \(preferences)")
    }
}
