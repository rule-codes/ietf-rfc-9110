import Foundation
import IANA_Media_Types
import Standard_Library_Extensions_Test_Support
import Testing

@testable import IETF_RFC_9110

@Suite
struct `HTTP.Negotiation Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
    @Suite struct Integration {}

    @Test(.hang)
    func `Quality value creation`() async throws {
        let q1 = try #require(HTTP.Negotiation.QualityValue(1000))
        #expect(q1.thousandths == 1000)

        let q0 = try #require(HTTP.Negotiation.QualityValue(0))
        #expect(q0.thousandths == 0)

        let q05 = try #require(HTTP.Negotiation.QualityValue(500))
        #expect(q05.thousandths == 500)
    }

    @Test(.hang)
    func `Quality value rejects values outside the closed range`() async throws {
        #expect(HTTP.Negotiation.QualityValue(1001) == nil)
        #expect(HTTP.Negotiation.QualityValue(-1) == nil)
    }

    @Test(.tags(.`section 12.4.2`, .`rule qvalue`, .`rule weight`), arguments: [(1000, "1"), (0, "0"), (500, "0.5"), (50, "0.05"), (5, "0.005"), (120, "0.12"), (999, "0.999")])
    func `Quality value description drops trailing zeros`(_ thousandths: Int, _ expected: String) throws {
        let quality = try #require(HTTP.Negotiation.QualityValue(thousandths))
        #expect(quality.description == expected)
    }

    @Test(.hang)
    func `Quality value comparison`() async throws {
        let q1 = try #require(HTTP.Negotiation.QualityValue(1000))
        let q05 = try #require(HTTP.Negotiation.QualityValue(500))
        let q0 = try #require(HTTP.Negotiation.QualityValue(0))

        #expect(q1 > q05)
        #expect(q05 > q0)
        #expect(q0 < q1)
    }

    @Test(.hang)
    func `Media type preference creation`() async throws {
        let pref = HTTP.Negotiation.MediaTypePreference(
            range: .init(.json),
            quality: try #require(HTTP.Negotiation.QualityValue(900))
        )

        #expect(pref.range == .init(.json))
        #expect(pref.quality.thousandths == 900)
    }

    @Test(.hang)
    func `Media type preference default quality`() async throws {
        let pref = HTTP.Negotiation.MediaTypePreference(range: .init(.json))

        #expect(pref.quality == .default)
        #expect(pref.quality.thousandths == 1000)
    }

    @Test(.hang)
    func `Quality value description`() async throws {
        let q1 = try #require(HTTP.Negotiation.QualityValue(1000))
        #expect(q1.description == "1")

        let q09 = try #require(HTTP.Negotiation.QualityValue(900))
        #expect(q09.description == "0.9")

        let q0 = try #require(HTTP.Negotiation.QualityValue(0))
        #expect(q0.description == "0")
    }

    @Test(.hang)
    func `Media type preference description`() async throws {
        let pref1 = HTTP.Negotiation.MediaTypePreference(range: .init(.json))
        #expect(pref1.description == "application/json")

        let pref2 = HTTP.Negotiation.MediaTypePreference(
            range: .init(.json),
            quality: try #require(HTTP.Negotiation.QualityValue(900))
        )
        #expect(pref2.description.contains("application/json"))
        #expect(pref2.description.contains("q=0.9"))
    }

    @Test(.tags(.`section 12.1`), .hang)
    func `Select media type skips zero quality preferences`() async throws {
        let refused = HTTP.Negotiation.MediaTypePreference(
            range: .init(.json),
            quality: try #require(HTTP.Negotiation.QualityValue(0))
        )
        let accepted = HTTP.Negotiation.MediaTypePreference(range: .init(.html))

        #expect(HTTP.Negotiation.selectMediaType(from: [.json], preferences: [refused]) == nil)
        #expect(HTTP.Negotiation.selectMediaType(from: [.json, .html], preferences: [refused, accepted]) == .html)
    }
}

extension `HTTP.Negotiation Tests` {
    @Suite
    struct `Best encoding` {
        let offered: [HTTP.Representation.Encoding] = [.gzip, .identity]

        func weighted(_ encoding: HTTP.Representation.Encoding, _ thousandths: Int) -> HTTP.Negotiation.EncodingPreference {
            HTTP.Negotiation.EncodingPreference(encoding: encoding, quality: HTTP.Negotiation.QualityValue(thousandths) ?? .default)
        }

        @Test
        func `a named offered encoding is chosen`() {
            #expect(HTTP.Negotiation.EncodingPreference.best(of: offered, accepting: [HTTP.Negotiation.EncodingPreference(encoding: .gzip)]) == .gzip)
        }

        @Test(.tags(.`section 12.4.3`))
        func `the wildcard accepts an encoding it does not name`() {
            #expect(HTTP.Negotiation.EncodingPreference.best(of: offered, accepting: [HTTP.Negotiation.EncodingPreference(encoding: "*")]) == .gzip)
        }

        @Test(.tags(.`section 12.5.3`, .`rule Accept-Encoding`, .`rule codings`))
        func `an encoding weighted zero is refused and identity is left`() {
            #expect(HTTP.Negotiation.EncodingPreference.best(of: offered, accepting: [weighted(.gzip, 0)]) == .identity)
        }

        @Test
        func `a named weight overrides the wildcard`() {
            #expect(HTTP.Negotiation.EncodingPreference.best(of: offered, accepting: [weighted("*", 500), weighted(.gzip, 0)]) == .identity)
        }

        @Test
        func `a named encoding with a lower weight still beats identity that is only acceptable by default`() {
            #expect(HTTP.Negotiation.EncodingPreference.best(of: offered, accepting: [weighted(.brotli, 1000), weighted(.gzip, 800)]) == .gzip)
        }

        @Test(.tags(.`section 12.1`))
        func `the higher weight wins between named encodings`() {
            let both: [HTTP.Representation.Encoding] = [.gzip, .brotli]
            #expect(HTTP.Negotiation.EncodingPreference.best(of: both, accepting: [weighted(.gzip, 500), weighted(.brotli, 900)]) == .brotli)
        }

        @Test(.tags(.`section 12.4.3`))
        func `an encoding the request does not name is not chosen`() {
            #expect(HTTP.Negotiation.EncodingPreference.best(of: offered, accepting: [HTTP.Negotiation.EncodingPreference(encoding: .brotli)]) == .identity)
            #expect(HTTP.Negotiation.EncodingPreference.best(of: [.gzip], accepting: [HTTP.Negotiation.EncodingPreference(encoding: .brotli)]) == nil)
        }

        @Test(.tags(.`section 12.5.3`, .`rule Accept-Encoding`, .`rule codings`))
        func `identity excluded by the wildcard leaves nothing`() {
            #expect(HTTP.Negotiation.EncodingPreference.best(of: [.identity], accepting: [weighted("*", 0)]) == nil)
        }

        @Test(.tags(.`section 12.5.3`, .`rule Accept-Encoding`, .`rule codings`))
        func `no preferences leave identity only`() {
            #expect(HTTP.Negotiation.EncodingPreference.best(of: offered, accepting: []) == .identity)
        }
    }
}

extension `HTTP.Negotiation Tests` {
    @Suite
    struct `Best language` {
        func preference(_ range: String, _ thousandths: Int = 1000) -> HTTP.Negotiation.LanguagePreference {
            HTTP.Negotiation.LanguagePreference(language: .init(unchecked: range), quality: HTTP.Negotiation.QualityValue(thousandths) ?? .default)
        }

        @Test(.tags(.`section 12.1`))
        func `The highest q-value wins`() {
            let preferences = [preference("fr", 500), preference("de", 900), preference("en", 100)]
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["en", "fr", "de"], accepting: preferences) == "de")
        }

        @Test
        func `A range matches a tag with more subtags`() {
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["fr", "en-GB"], accepting: [preference("en")]) == "en-GB")
        }

        @Test
        func `A range does not match a tag that only shares a prefix`() {
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["eng"], accepting: [preference("en")]) == nil)
        }

        @Test
        func `A more specific range does not match a shorter tag`() {
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["en"], accepting: [preference("en-GB")]) == nil)
        }

        @Test
        func `Matching ignores case`() {
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["en-GB"], accepting: [preference("EN-gb")]) == "en-GB")
        }

        @Test(.tags(.`section 12.4.3`))
        func `The wildcard matches anything`() {
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["nl"], accepting: [preference("*", 300)]) == "nl")
        }

        @Test
        func `A named range wins over the wildcard at the same q-value`() {
            let preferences = [preference("*"), preference("de")]
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["fr", "de"], accepting: preferences) == "de")
        }

        @Test
        func `q=0 excludes a language`() {
            let preferences = [preference("*"), preference("fr", 0)]
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["fr"], accepting: preferences) == nil)
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["fr", "de"], accepting: preferences) == "de")
        }

        @Test
        func `The most specific range sets the quality`() {
            let preferences = [preference("en", 0), preference("en-GB", 500)]
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["en-US"], accepting: preferences) == nil)
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["en-US", "en-GB"], accepting: preferences) == "en-GB")
        }

        @Test
        func `On a tie the range listed first wins`() {
            let preferences = [preference("fr"), preference("en")]
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["en", "fr"], accepting: preferences) == "fr")
        }

        @Test
        func `On a tie for the same range the language offered first wins`() {
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["en-US", "en-GB"], accepting: [preference("en")]) == "en-US")
        }

        @Test
        func `No preferences accepts the first language offered`() {
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["de", "en"], accepting: []) == "de")
            #expect(HTTP.Negotiation.LanguagePreference.best(of: [], accepting: []) == nil)
        }

        @Test
        func `No match gives nil`() {
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["de"], accepting: [preference("fr")]) == nil)
        }
    }
}

extension `HTTP.Negotiation Tests` {
    @Suite
    struct `Lookup language` {
        func preference(_ range: String, _ thousandths: Int = 1000) -> HTTP.Negotiation.LanguagePreference {
            HTTP.Negotiation.LanguagePreference(language: .init(unchecked: range), quality: HTTP.Negotiation.QualityValue(thousandths) ?? .default)
        }

        @Test
        func `A regional range falls back to its language`() {
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["en", "nl"], accepting: [preference("nl-BE")]) == "nl")
        }

        @Test
        func `The fallback keeps the quality of its range`() {
            let preferences = [preference("nl-BE"), preference("en", 500)]
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["en", "nl"], accepting: preferences) == "nl")
        }

        @Test
        func `An offer that matches the range exactly wins over the fallback`() {
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["nl-BE", "nl"], accepting: [preference("nl-BE")]) == "nl-BE")
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["nl", "nl-BE"], accepting: [preference("nl-BE")]) == "nl-BE")
        }

        @Test
        func `The wildcard ranks after every named range`() {
            let preferences = [preference("*"), preference("de")]
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["fr", "de"], accepting: preferences) == "de")
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["en", "nl"], accepting: [preference("*"), preference("nl-BE")]) == "nl")
        }

        @Test
        func `best does not fall back`() {
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["en", "nl"], accepting: [preference("nl-BE")]) == nil)
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["en", "nl"], accepting: [preference("nl-BE"), preference("en", 500)]) == "en")
        }

        @Test
        func `A lower fallback quality loses to a higher named quality`() {
            let preferences = [preference("nl-BE", 400), preference("en", 500)]
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["en", "nl"], accepting: preferences) == "en")
        }

        @Test
        func `On a tie the range listed first wins, fallback or not`() {
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["fr", "nl"], accepting: [preference("nl-BE"), preference("fr")]) == "nl")
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["fr", "nl"], accepting: [preference("fr"), preference("nl-BE")]) == "fr")
        }

        @Test
        func `A fallback gives only the exact shorter tag`() {
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["nl-NL"], accepting: [preference("nl-BE")]) == nil)
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["n"], accepting: [preference("nl-BE")]) == nil)
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["nl-B"], accepting: [preference("nl-BE")]) == nil)
        }

        @Test
        func `A range falls back over more than one subtag, the longest tag first`() {
            let range = [preference("zh-Hant-TW")]
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["en", "zh"], accepting: range) == "zh")
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["zh", "zh-Hant"], accepting: range) == "zh-Hant")
        }

        @Test
        func `A truncation does not stop at a single-character subtag`() {
            let range = [preference("de-x-private")]
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["de-x"], accepting: range) == nil)
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["de-x", "de"], accepting: range) == "de")
        }

        @Test
        func `The fallback ignores case`() {
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["NL"], accepting: [preference("nl-be")]) == "NL")
        }

        @Test
        func `A range that matches without truncation sets the quality before a fallback`() {
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["nl"], accepting: [preference("nl-BE"), preference("nl", 0)]) == nil)
            let preferences = [preference("nl-BE"), preference("nl", 300), preference("en", 500)]
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["en", "nl"], accepting: preferences) == "en")
        }

        @Test
        func `A range of q=0 does not fall back`() {
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["nl"], accepting: [preference("nl-BE", 0)]) == nil)
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["nl"], accepting: [preference("nl-BE", 0), preference("*", 500)]) == "nl")
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["nl-BE", "nl"], accepting: [preference("nl-BE", 0), preference("nl")]) == "nl")
        }

        @Test
        func `A fallback sets the quality before the wildcard`() {
            let preferences = [preference("nl-BE", 200), preference("*", 800)]
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["nl", "en"], accepting: preferences) == "en")
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["nl"], accepting: preferences) == "nl")
        }

        @Test
        func `Of two ranges that fall back to one tag, the higher quality counts`() {
            let preferences = [preference("nl-NL", 300), preference("nl-BE", 800), preference("en", 500)]
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["en", "nl"], accepting: preferences) == "nl")
        }

        @Test
        func `No preferences accepts the first language offered`() {
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["de", "en"], accepting: []) == "de")
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: [], accepting: []) == nil)
        }

        @Test
        func `No match gives nil`() {
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["de"], accepting: [preference("fr-CA")]) == nil)
        }

        static let offers: [[HTTP.Representation.Language]] = [
            ["en", "fr", "de"], ["fr", "en-GB"], ["eng"], ["en"], ["en-GB"], ["nl"], ["fr", "de"], ["fr"],
            ["en-US", "en-GB"], ["en", "fr"], ["de", "en"], ["de"], [],
        ]

        static let fields: [[(String, Int)]] = [
            [("fr", 500), ("de", 900), ("en", 100)], [("en", 1000)], [("EN-gb", 1000)], [("*", 300)],
            [("*", 1000), ("de", 1000)], [("*", 1000), ("fr", 0)], [("en", 0), ("en-GB", 500)],
            [("fr", 1000), ("en", 1000)], [("en-US", 1000), ("en", 900)], [],
        ]

        @Test(arguments: offers)
        func `Where best gives a language without a regional range in play, lookup gives the same`(
            offered: [HTTP.Representation.Language]
        ) {
            for field in Self.fields {
                let preferences = field.map { preference($0.0, $0.1) }
                let filtered = HTTP.Negotiation.LanguagePreference.best(of: offered, accepting: preferences)
                let offeredShorter = offered.contains { tag in
                    preferences.contains { $0.language.value.lowercased().hasPrefix(tag.tag.lowercased() + "-") }
                }
                guard !offeredShorter else { continue }
                #expect(HTTP.Negotiation.LanguagePreference.lookup(of: offered, accepting: preferences) == filtered)
            }
        }
    }
}
