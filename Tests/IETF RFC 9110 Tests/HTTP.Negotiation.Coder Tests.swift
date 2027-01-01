#if Coder
    import Byte
    import IANA_Media_Types
    import Foundation
    import IETF_RFC_9110
    import Serializer
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite
    struct `HTTP.Negotiation.Coder Tests` {

        @Test(.hang)
        func `Quality value parsing`() async throws {
            let q1 = HTTP.Negotiation.QualityValue.parse("1.0")
            #expect(q1?.thousandths == 1000)

            let q05 = HTTP.Negotiation.QualityValue.parse("0.5")
            #expect(q05?.thousandths == 500)

            #expect(HTTP.Negotiation.QualityValue.parse("0.1234") == nil)
            #expect(HTTP.Negotiation.QualityValue.parse("1.001") == nil)

            let invalid = HTTP.Negotiation.QualityValue.parse("invalid")
            #expect(invalid == nil)
        }

        @Test(.hang)
        func `Media type preference parsing - simple`() async throws {
            let prefs = HTTP.Negotiation.MediaTypePreference.parse("application/json")

            #expect(prefs.count == 1)
            #expect(prefs[0].range == .init(.json))
            #expect(prefs[0].quality.thousandths == 1000)
        }

        @Test(.hang)
        func `Media type preference parsing - with quality`() async throws {
            let prefs = HTTP.Negotiation.MediaTypePreference.parse("application/json;q=0.9")

            #expect(prefs.count == 1)
            #expect(prefs[0].range == .init(.json))
            #expect(prefs[0].quality.thousandths == 900)
        }

        @Test(.hang)
        func `Malformed explicit weights are rejected by every preference parser`() async throws {
            #expect(
                HTTP.Negotiation.MediaTypePreference.parse("application/json;q=1.001")
                    .isEmpty
            )
            #expect(
                HTTP.Negotiation.CharsetPreference.parse("utf-8;q=0.1234").isEmpty
            )
            #expect(
                HTTP.Negotiation.EncodingPreference.parse("gzip;q=invalid").isEmpty
            )
            #expect(
                HTTP.Negotiation.LanguagePreference.parse("en;q=").isEmpty
            )
        }

        @Test(.hang)
        func `Media type preference parsing - multiple`() async throws {
            let prefs = HTTP.Negotiation.MediaTypePreference.parse(
                "text/html, application/json;q=0.9, */*;q=0.1"
            )

            #expect(prefs.count == 3)

            #expect(prefs[0].range == .init(.html))
            #expect(prefs[0].quality.thousandths == 1000)

            #expect(prefs[1].range == .init(.json))
            #expect(prefs[1].quality.thousandths == 900)

            #expect(prefs[2].range == .any)
            #expect(prefs[2].quality.thousandths == 100)
        }

        @Test(.hang)
        func `Media type preference parsing - specificity`() async throws {

            let prefs = HTTP.Negotiation.MediaTypePreference.parse(
                "*/*;q=0.5, application/*;q=0.5, application/json;q=0.5"
            )

            #expect(prefs.count == 3)

            #expect(prefs[0].range == .init(.json))
            #expect(prefs[1].range == .init(type: .application))
            #expect(prefs[2].range == .any)
        }

        @Test(.hang)
        func `Select media type - exact match`() async throws {
            let available = [HTTP.MediaType.json, HTTP.MediaType.xml]
            let selected = HTTP.Negotiation.selectMediaType(
                from: available,
                acceptHeader: "application/json"
            )

            #expect(selected == .json)
        }

        @Test(.tags(.`section 12.5.1`, .`rule Accept`, .`rule media-range`), .hang)
        func `Select media type - quality preference`() async throws {
            let available = [HTTP.MediaType.json, HTTP.MediaType.xml]
            let selected = HTTP.Negotiation.selectMediaType(
                from: available,
                acceptHeader: "application/xml;q=0.9, application/json;q=1.0"
            )

            #expect(selected == .json)
        }

        @Test(.hang)
        func `Select media type - wildcard`() async throws {
            let available = [HTTP.MediaType.json, HTTP.MediaType.html]
            let selected = HTTP.Negotiation.selectMediaType(
                from: available,
                acceptHeader: "text/*"
            )

            #expect(selected == .html)
        }

        @Test(.hang)
        func `Select media type - wildcard all`() async throws {
            let available = [HTTP.MediaType.json, HTTP.MediaType.html]
            let selected = HTTP.Negotiation.selectMediaType(
                from: available,
                acceptHeader: "*/*"
            )

            #expect(selected == .json)
        }

        @Test(.hang)
        func `Select media type - no match`() async throws {
            let available = [HTTP.MediaType.json]
            let selected = HTTP.Negotiation.selectMediaType(
                from: available,
                acceptHeader: "text/html"
            )

            #expect(selected == nil)
        }

        @Test(.hang)
        func `Select media types - multiple`() async throws {
            let available = [HTTP.MediaType.json, HTTP.MediaType.xmlApp, HTTP.MediaType.html]
            let selected = HTTP.Negotiation.selectMediaTypes(
                from: available,
                acceptHeader: "application/json;q=1.0, application/xml;q=0.9, text/html;q=0.5"
            )

            #expect(selected.count == 3)
            #expect(selected[0] == .json)
            #expect(selected[1] == .xmlApp)
            #expect(selected[2] == .html)
        }

        @Test(.hang)
        func `Select media types - wildcard`() async throws {
            let available = [HTTP.MediaType.json, HTTP.MediaType.xml, HTTP.MediaType.html]
            let selected = HTTP.Negotiation.selectMediaTypes(
                from: available,
                acceptHeader: "application/*;q=1.0, */*;q=0.1"
            )

            #expect(selected.count == 3)

            #expect(selected[0] == .json || selected[0] == .xml)
        }

        @Test(.hang)
        func `Select media types - zero quality excluded`() async throws {
            let available = [HTTP.MediaType.json, HTTP.MediaType.html]
            let selected = HTTP.Negotiation.selectMediaTypes(
                from: available,
                acceptHeader: "application/json;q=1.0, text/html;q=0"
            )

            #expect(selected.count == 1)
            #expect(selected[0] == .json)
        }

        @Test(.tags(.`section 12.5.4`, .`rule Accept-Language`, .`rule language-range`))
        func `A field with q-values picks the highest`() {
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["en", "nl", "de"], accepting: "nl;q=0.8, de, en;q=0.5") == "de")
        }

        @Test(.tags(.`section 12.5.4`, .`rule Accept-Language`, .`rule language-range`))
        func `A field range matches a regional tag`() {
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["fr", "en-GB"], accepting: "en-US, en;q=0.9") == "en-GB")
        }

        @Test
        func `A field with the wildcard and q=0`() {
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["fr", "de"], accepting: "*;q=0.5, fr;q=0") == "de")
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["fr"], accepting: "*;q=0.5, fr;q=0") == nil)
        }

        @Test
        func `An empty field accepts the first language offered`() {
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["de", "en"], accepting: "") == "de")
        }

        @Test
        func `A tie in the field goes to the range listed first`() {
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["en", "fr"], accepting: "fr, en") == "fr")
        }

        @Test(.tags(.`section 12.5.4`, .`rule Accept-Language`, .`rule language-range`))
        func `A field with a regional range falls back to its language in lookup`() {
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["en", "nl"], accepting: "nl-BE") == "nl")
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["en", "nl"], accepting: "nl-BE, en;q=0.5") == "nl")
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["nl", "nl-BE"], accepting: "nl-BE") == "nl-BE")
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["en", "nl"], accepting: "*, nl-BE") == "nl")
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["en", "nl"], accepting: "nl-BE") == nil)
        }

        @Test
        func `An empty field, or one that does not parse, accepts the first language offered in lookup`() {
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["de", "en"], accepting: "") == "de")
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: ["de", "en"], accepting: "nl-BE;q=2") == "de")
        }
    }
    extension `HTTP.Negotiation.Coder Tests` {
        @Test(.tags(.`section 12.3`, .`section 12.5.2`, .`section 12.5.4`, .`rule Accept-Charset`, .`rule Accept-Language`, .`rule language-range`))
        func `preferences are read in order of quality and written back`() throws {
            let charsets = HTTP.Negotiation.CharsetPreference.parse("latin1;q=0.5, utf-8")
            #expect(charsets.map(\.charset) == ["utf-8", "latin1"])
            #expect(HTTP.Negotiation.CharsetPreference.parse("@").isEmpty)
            var buffer: [Byte] = []
            try HTTP.Negotiation.CharsetPreference.coder.serialize(charsets[1], into: &buffer)
            #expect(String(decoding: buffer.map(\.bitPattern), as: UTF8.self) == "latin1;q=0.5")

            let encodings = HTTP.Negotiation.EncodingPreference.parse("br;Q=0.5, gzip")
            #expect(encodings.map(\.encoding.value) == ["gzip", "br"])
            #expect(HTTP.Negotiation.EncodingPreference.parse("@").isEmpty)
            buffer = []
            try HTTP.Negotiation.EncodingPreference.coder.serialize(encodings[1], into: &buffer)
            #expect(String(decoding: buffer.map(\.bitPattern), as: UTF8.self) == "br;q=0.5")

            let languages = HTTP.Negotiation.LanguagePreference.parse("nl;q=0.5, en, en-GB")
            #expect(languages.map(\.language.value) == ["en-GB", "en", "nl"])
            #expect(HTTP.Negotiation.LanguagePreference.parse("@").isEmpty)
            buffer = []
            try HTTP.Negotiation.LanguagePreference.coder.serialize(languages[2], into: &buffer)
            #expect(String(decoding: buffer.map(\.bitPattern), as: UTF8.self) == "nl;q=0.5")

            #expect(HTTP.Negotiation.MediaTypePreference.parse("@").isEmpty)
            #expect(HTTP.Negotiation.QualityValue.parse("0.5") != nil)
            #expect(HTTP.Negotiation.QualityValue.parse("2") == nil)
        }

        @Test
        func `an offered language is chosen by the accepted field, and none when the field asks for none`() {
            let offered: [HTTP.Representation.Language] = [.english, .dutch]
            #expect(HTTP.Negotiation.LanguagePreference.best(of: offered, accepting: "nl, en;q=0.5") == .dutch)
            #expect(HTTP.Negotiation.LanguagePreference.best(of: offered, accepting: "@") == .english)
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: offered, accepting: "nl-NL") == .dutch)
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: offered, accepting: "@") == .english)
            #expect(HTTP.Negotiation.LanguagePreference.lookup(of: [.french], accepting: "de") == nil)
        }
    }
#endif
