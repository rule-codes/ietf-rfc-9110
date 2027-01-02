#if Coder
    import Byte
    import IANA_Media_Types
    import IETF_RFC_9110
    import Parser
    import Testing

    @Suite
    struct `HTTP.Negotiation+Coder Tests` {
        static let table = "text/*;q=0.3, text/plain;q=0.7, text/plain;format=flowed, text/plain;format=fixed;q=0.4, */*;q=0.5"

        static func quality(of text: String, in field: String) throws -> Int? {
            let mediaType = try IETF.RFC.`6838`.MediaType(text)
            let preferences = HTTP.Negotiation.MediaTypePreference.parse(field)
            return preferences.filter { $0.range.contains(mediaType) }
                .max { $0.range.specificity < $1.range.specificity }?
                .quality.thousandths
        }

        @Test(
            .tags(.`section 12.5.1`, .`rule Accept`, .`rule media-range`),
            arguments: [
                ("text/plain;format=flowed", "text/plain"),
                ("text/plain", "image/jpeg"),
                ("image/jpeg", "text/plain;format=fixed"),
                ("text/plain;format=fixed", "text/html;level=3"),
            ]
        )
        func `selection follows the qualities of Table 5`(higher: String, lower: String) throws {
            let preferred = try IETF.RFC.`6838`.MediaType(higher)
            let other = try IETF.RFC.`6838`.MediaType(lower)
            let selected = HTTP.Negotiation.selectMediaTypes(from: [other, preferred], acceptHeader: Self.table)
            #expect(selected == [preferred, other])
        }

        @Test(
            .tags(.`section 12.5.1`, .`rule Accept`, .`rule media-range`),
            arguments: [
                ("text/plain;format=flowed", 1000),
                ("text/plain", 700),
                ("text/html", 300),
                ("image/jpeg", 500),
                ("text/plain;format=fixed", 400),
                ("text/html;level=3", 300),
            ]
        )
        func `the rows of Table 5, the last as verified erratum 7138 corrects it`(mediaType: String, expected: Int) throws {
            #expect(try Self.quality(of: mediaType, in: Self.table) == expected)
        }

        @Test(.tags(.`section 12.5.1`, .`rule Accept`, .`rule media-range`))
        func `the precedence example orders the ranges by specificity`() {
            let preferences = HTTP.Negotiation.MediaTypePreference.parse("text/*, text/plain, text/plain;format=flowed, */*")
            #expect(preferences.map(\.range.description) == ["text/plain; format=flowed", "text/plain", "text/*", "*/*"])
        }

        @Test(.tags(.`section 12.4.3`))
        func `a more specific refusal overrides the wildcard`() {
            #expect(HTTP.Negotiation.selectMediaType(from: [.html], acceptHeader: "text/html;q=0, */*") == nil)
        }

        @Test(.tags(.`section 12.4.1`))
        func `a request without Accept has no preference, and an empty field asks for nothing`() {
            #expect(HTTP.Negotiation.selectMediaType(from: [.json, .html], preferences: []) == .json)
            #expect(HTTP.Negotiation.selectMediaType(from: [.json], acceptHeader: nil) == .json)
            #expect(HTTP.Negotiation.selectMediaTypes(from: [.json, .html], acceptHeader: nil) == [.json, .html])
            #expect(HTTP.Negotiation.selectMediaType(from: [.json], acceptHeader: "") == nil)
            #expect(HTTP.Negotiation.selectMediaTypes(from: [.json], acceptHeader: "") == [])
        }

        @Test(.tags(.`section 12.3`, .`section 12.4.1`, .`section 12.5.3`, .`rule Accept-Encoding`, .`rule codings`))
        func `the Accept-Encoding examples`() {
            let offered: [HTTP.Representation.Encoding] = [.brotli, .gzip, .identity]
            func best(_ field: String?) -> HTTP.Representation.Encoding? {
                HTTP.Negotiation.EncodingPreference.best(
                    of: offered,
                    accepting: field.map(HTTP.Negotiation.EncodingPreference.parse)
                )
            }
            #expect(best(nil) == .brotli)
            #expect(best("") == .identity)
            #expect(best("compress, gzip") == .gzip)
            #expect(best("*") == .brotli)
            #expect(best("compress;q=0.5, gzip;q=1.0") == .gzip)
            #expect(best("gzip;q=1.0, identity; q=0.5, *;q=0") == .gzip)
        }

        @Test(.tags(.`section 12.5.1`, .`rule Accept`, .`rule media-range`))
        func `a parameter named q is the weight wherever it stands`() throws {
            let preference = try #require(HTTP.Negotiation.MediaTypePreference.parse("text/html;Q=0.5;level=1").first)
            #expect(preference.quality.thousandths == 500)
            #expect(preference.range.description == "text/html; level=1")
        }

        @Test(
            .tags(.`section 5.6.6`, .`rule parameter`, .`rule parameter-name`, .`rule parameter-value`, .`rule parameters`),
            arguments: [
                ("text/plain;", 1), ("text/plain; ;", 1), ("text/plain;;q=1;", 1), ("text/plain ; , text/html", 2),
            ]
        )
        func `empty parameters are allowed`(field: String, count: Int) throws {
            let plain = try IETF.RFC.`6838`.MediaType("text/plain")
            let preferences = HTTP.Negotiation.MediaTypePreference.parse(field)
            #expect(preferences.contains { $0.range == .init(plain) })
            #expect(preferences.count == count)
        }

        @Test(
            .tags(.`section 5.6.1.2`, .`rule example-list`, .`rule example-list-elmt`),
            arguments: [
                ("foo,bar", ["foo", "bar"]),
                ("foo ,bar,", ["foo", "bar"]),
                ("foo , ,bar,charlie", ["foo", "bar", "charlie"]),
                ("", []),
                (",", []),
                (",   ,", []),
            ]
        )
        func `a recipient accepts the empty list elements of section 5.6.1.2`(field: String, expected: [String]) {
            #expect(HTTP.Field.Value.tokens(in: field) == expected)
            #expect(HTTP.Field.Value.directives(in: field).map(\.name) == expected)
            #expect(HTTP.Negotiation.CharsetPreference.parse(field).map(\.charset) == expected)
            #expect(HTTP.Negotiation.EncodingPreference.parse(field).map(\.encoding.value) == expected)
            #expect(HTTP.Negotiation.LanguagePreference.parse(field).map(\.language.value).sorted() == expected.sorted())
        }

        @Test
        func `a trailing comma leaves media ranges and entity tags`() {
            #expect(HTTP.Negotiation.MediaTypePreference.parse("text/html, ,text/plain,").count == 2)
            #expect(HTTP.Precondition.parseIfMatch("\"a\", ,\"b\",")?.headerValue == "\"a\", \"b\"")
        }

        @Test(.tags(.`section 8.4.1.1`, .`section 8.4.1.3`))
        func `x-gzip and x-compress are gzip and compress`() {
            #expect(HTTP.Representation.Encoding("X-Gzip") == .gzip)
            #expect(HTTP.Representation.Encoding("x-compress") == .compress)
            let accepted = HTTP.Negotiation.EncodingPreference.parse("x-gzip")
            #expect(HTTP.Negotiation.EncodingPreference.best(of: [.gzip], accepting: accepted) == .gzip)
        }

        @Test(.tags(.`section 12.5.5`, .`rule Vary`))
        func `a Vary list that holds a star varies on everything`() {
            #expect(HTTP.Negotiation.Vary.parse("Accept-Encoding, *") == .all)
            #expect(HTTP.Negotiation.Vary(fieldNames: ["accept", "*"]) == .all)
        }

        @Test(arguments: ["\"a\u{1}b\"", "\"a\u{7F}b\"", "\"a\nb\""])
        func `a quoted string with a control character is invalid`(field: String) {
            #expect(HTTP.Representation.Validator.EntityTag.parse(field) == nil)
        }

        @Test
        func `a quoted string keeps tabs and refuses octets that are not UTF-8`() throws {
            var tabbed = ArraySlice([Byte](utf8: "\"a\tb\""))
            #expect(try HTTP.QuotedString.coder.parse(&tabbed) == "a\tb")
            var input = ArraySlice([Byte](bitPatterns: [0x22, 0x61, 0xFF, 0x22]))
            #expect(throws: HTTP.QuotedString.Error.self) {
                try HTTP.QuotedString.coder.parse(&input)
            }
        }
    }
#endif
