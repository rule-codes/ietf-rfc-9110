import IETF_RFC_6838
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Negotiation.Preference Tests` {
    let half: HTTP.Negotiation.QualityValue

    init() throws {
        half = try #require(HTTP.Negotiation.QualityValue(500))
    }

    @Test
    func `a preference is written with its weight unless that is 1`() {
        #expect(HTTP.Negotiation.CharsetPreference(charset: "UTF-8", quality: half).description == "utf-8;q=0.5")
        #expect(HTTP.Negotiation.CharsetPreference(charset: "UTF-8").description == "utf-8")
        let language = HTTP.Negotiation.LanguageRange(unchecked: "nl")
        #expect(HTTP.Negotiation.LanguagePreference(language: language, quality: half).description == "nl;q=0.5")
        #expect(HTTP.Negotiation.LanguagePreference(language: language).description == "nl")
    }

    @Test
    func `lookup passes over a longer tag that is no range of the language`() {
        let ranges = ["nlx", "nl-be"].map { HTTP.Negotiation.LanguagePreference(language: .init(unchecked: $0)) }
        #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["nl"], accepting: ranges) == "nl")
        #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["nl"], accepting: Array(ranges.prefix(1))) == nil)
    }

    @Test(.tags(.`section 8.3.2`))
    func `the charset of a media range is compared without case, another parameter with it`() throws {
        func range(_ name: String, _ value: String) throws -> HTTP.MediaRange {
            HTTP.MediaRange(try media(name, value))
        }
        func media(_ name: String, _ value: String) throws -> HTTP.MediaType {
            HTTP.MediaType(type: try .init("text"), subtype: try .init("plain"), parameters: [.init(name: try .init(name), value: value)])
        }
        #expect(try range("charset", "UTF-8").contains(try media("charset", "utf-8")))
        #expect(try !range("version", "A").contains(try media("version", "a")))
    }

    @Test(.tags(.`section 12.1`))
    func `media types are chosen by quality, and in the order offered at the same quality`() throws {
        let names = ["a", "b", "c", "d"]
        let offered = try names.map { HTTP.MediaType(type: try .init("x"), subtype: try .init($0), parameters: []) }
        let preferences = zip(offered, [half, .default, half, .default]).map {
            HTTP.Negotiation.MediaTypePreference(range: .init($0), quality: $1)
        }
        let selected = HTTP.Negotiation.selectMediaTypes(from: offered, preferences: preferences)
        #expect(selected.map(\.subtype.description) == ["b", "d", "a", "c"])
    }
}

extension `HTTP.Negotiation.Preference Tests` {
    @Test
    func `an encoding preference is written with its weight unless that is 1`() {
        #expect(HTTP.Negotiation.EncodingPreference(encoding: .gzip, quality: half).description == "gzip;q=0.5")
        #expect(HTTP.Negotiation.EncodingPreference(encoding: .gzip).description == "gzip")
    }

    @Test
    func `of two languages one range falls back to, the longer wins`() {
        let range = [HTTP.Negotiation.LanguagePreference(language: .init(unchecked: "zh-hant-tw"))]
        #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["zh", "zh-Hant"], accepting: range) == "zh-Hant")
        #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["zh-Hant", "zh"], accepting: range) == "zh-Hant")
    }
}

extension `HTTP.Negotiation.Preference Tests` {
    @Test(.tags(.`section 8.3.2`, .`section 12.4.3`, .`section 12.5.2`, .`rule Accept-Charset`))
    func `a charset is chosen by its quality, and the wildcard stands for those not named`() {
        let preferences: [HTTP.Negotiation.CharsetPreference] = [
            .init(charset: "ISO-8859-5", quality: half), .init(charset: "ascii", quality: .zero), .init(charset: "*"),
        ]
        #expect(HTTP.Negotiation.CharsetPreference.best(of: ["iso-8859-5", "UTF-8"], accepting: preferences) == "UTF-8")
        #expect(HTTP.Negotiation.CharsetPreference.best(of: ["ASCII", "iso-8859-5"], accepting: preferences) == "iso-8859-5")
        #expect(HTTP.Negotiation.CharsetPreference.best(of: ["utf-16", "utf-8"], accepting: preferences) == "utf-16")
        #expect(HTTP.Negotiation.CharsetPreference.best(of: ["utf-8"], accepting: [.init(charset: "ascii")]) == nil)
        #expect(HTTP.Negotiation.CharsetPreference.best(of: ["utf-8", "ascii"], accepting: nil) == "utf-8")
    }

    @Test
    func `of two preferences for one charset the first counts`() {
        let preferences: [HTTP.Negotiation.CharsetPreference] = [.init(charset: "utf-8", quality: .zero), .init(charset: "UTF-8")]
        #expect(HTTP.Negotiation.CharsetPreference.best(of: ["utf-8"], accepting: preferences) == nil)
        #expect(HTTP.Negotiation.CharsetPreference.best(of: ["utf-8"], accepting: preferences.reversed()) == "utf-8")
    }
}
