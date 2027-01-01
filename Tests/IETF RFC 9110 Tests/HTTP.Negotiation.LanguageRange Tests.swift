import Foundation
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Negotiation.LanguageRange Tests` {

    @Test(.tags(.`section 12.5.4`, .`rule Accept-Language`, .`rule language-range`))
    func `A basic range or the wildcard is accepted`() throws {
        #expect(try IETF.RFC.`9110`.Negotiation.LanguageRange("*") == .any)
        #expect(try IETF.RFC.`9110`.Negotiation.LanguageRange("en").value == "en")
        #expect(try IETF.RFC.`9110`.Negotiation.LanguageRange("en-GB").value == "en-GB")
        #expect(try IETF.RFC.`9110`.Negotiation.LanguageRange("de-1996").value == "de-1996")
        #expect(try IETF.RFC.`9110`.Negotiation.LanguageRange("abcdefgh-12345678").value == "abcdefgh-12345678")
    }

    @Test(.tags(.`section 12.5.4`, .`rule Accept-Language`, .`rule language-range`), arguments: ["", "en_US", "e1", "1996", "abcdefghi", "en-123456789", "-en", "en-", "en--GB", "*-CH"])
    func `Anything else is refused`(text: String) {
        #expect(throws: IETF.RFC.`9110`.Negotiation.LanguageRange.Error.self) {
            _ = try IETF.RFC.`9110`.Negotiation.LanguageRange(text)
        }
    }
}

extension `HTTP.Negotiation.LanguageRange Tests` {
    @Test
    func `ranges and preferences are written as their header text`() throws {
        let range = try HTTP.Negotiation.LanguageRange("en-GB")
        #expect(range.description == "en-GB")
        #expect(HTTP.Negotiation.LanguagePreference(language: range, quality: .default).description == "en-GB")
        #expect(HTTP.Negotiation.CharsetPreference(charset: "utf-8", quality: .default).description == "utf-8")
        #expect(HTTP.Negotiation.EncodingPreference(encoding: .gzip, quality: .default).description == "gzip")
    }

    @Test(.tags(.`section 8.5`, .`rule Content-Language`))
    func `a language goes and comes back through its header and coded forms`() throws {
        #expect(HTTP.Representation.Language.formatHeader([.english, .dutch]) == "en, nl")
        let coded = try JSONEncoder().encode([HTTP.Representation.Language.french])
        #expect(try JSONDecoder().decode([HTTP.Representation.Language].self, from: coded) == [.french])
    }
}
