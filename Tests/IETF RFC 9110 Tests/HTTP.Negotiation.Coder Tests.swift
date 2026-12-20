#if Coder
    import IANA_Media_Types
    import Foundation
    import IETF_RFC_9110
    import Testing

    @Suite
    struct `HTTP.Negotiation.Coder Tests` {

        @Test(.timeLimit(.minutes(1)))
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

        @Test(.timeLimit(.minutes(1)))
        func `Media type preference parsing - simple`() async throws {
            let prefs = HTTP.Negotiation.MediaTypePreference.parse("application/json")

            #expect(prefs.count == 1)
            #expect(prefs[0].range == .init(.json))
            #expect(prefs[0].quality.thousandths == 1000)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Media type preference parsing - with quality`() async throws {
            let prefs = HTTP.Negotiation.MediaTypePreference.parse("application/json;q=0.9")

            #expect(prefs.count == 1)
            #expect(prefs[0].range == .init(.json))
            #expect(prefs[0].quality.thousandths == 900)
        }

        @Test(.timeLimit(.minutes(1)))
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

        @Test(.timeLimit(.minutes(1)))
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

        @Test(.timeLimit(.minutes(1)))
        func `Media type preference parsing - specificity`() async throws {

            let prefs = HTTP.Negotiation.MediaTypePreference.parse(
                "*/*;q=0.5, application/*;q=0.5, application/json;q=0.5"
            )

            #expect(prefs.count == 3)

            #expect(prefs[0].range == .init(.json))
            #expect(prefs[1].range == .init(type: .application))
            #expect(prefs[2].range == .any)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Select media type - exact match`() async throws {
            let available = [HTTP.MediaType.json, HTTP.MediaType.xml]
            let selected = HTTP.Negotiation.selectMediaType(
                from: available,
                acceptHeader: "application/json"
            )

            #expect(selected == .json)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Select media type - quality preference`() async throws {
            let available = [HTTP.MediaType.json, HTTP.MediaType.xml]
            let selected = HTTP.Negotiation.selectMediaType(
                from: available,
                acceptHeader: "application/xml;q=0.9, application/json;q=1.0"
            )

            #expect(selected == .json)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Select media type - wildcard`() async throws {
            let available = [HTTP.MediaType.json, HTTP.MediaType.html]
            let selected = HTTP.Negotiation.selectMediaType(
                from: available,
                acceptHeader: "text/*"
            )

            #expect(selected == .html)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Select media type - wildcard all`() async throws {
            let available = [HTTP.MediaType.json, HTTP.MediaType.html]
            let selected = HTTP.Negotiation.selectMediaType(
                from: available,
                acceptHeader: "*/*"
            )

            #expect(selected == .json)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Select media type - no match`() async throws {
            let available = [HTTP.MediaType.json]
            let selected = HTTP.Negotiation.selectMediaType(
                from: available,
                acceptHeader: "text/html"
            )

            #expect(selected == nil)
        }

        @Test(.timeLimit(.minutes(1)))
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

        @Test(.timeLimit(.minutes(1)))
        func `Select media types - wildcard`() async throws {
            let available = [HTTP.MediaType.json, HTTP.MediaType.xml, HTTP.MediaType.html]
            let selected = HTTP.Negotiation.selectMediaTypes(
                from: available,
                acceptHeader: "application/*;q=1.0, */*;q=0.1"
            )

            #expect(selected.count == 3)

            #expect(selected[0] == .json || selected[0] == .xml)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Select media types - zero quality excluded`() async throws {
            let available = [HTTP.MediaType.json, HTTP.MediaType.html]
            let selected = HTTP.Negotiation.selectMediaTypes(
                from: available,
                acceptHeader: "application/json;q=1.0, text/html;q=0"
            )

            #expect(selected.count == 1)
            #expect(selected[0] == .json)
        }

        @Test
        func `A field with q-values picks the highest`() {
            #expect(HTTP.Negotiation.LanguagePreference.best(of: ["en", "nl", "de"], accepting: "nl;q=0.8, de, en;q=0.5") == "de")
        }

        @Test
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

        @Test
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
#endif
