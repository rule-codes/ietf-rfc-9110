#if Coder
    import Byte
    import Coder
    import Cursor
    import Foundation
    import IETF_RFC_5322
    @testable import IETF_RFC_9110
    import Parser
    import Serializer
    import Testing

    @Suite
    struct `Coder Refusal Tests` {
        static func bytes(_ text: String) -> [Byte] { .init(utf8: text) }

        static func text(_ bytes: [Byte]) -> String { String(decoding: bytes.map(\.bitPattern), as: UTF8.self) }

        static func byte(_ octet: UInt8) -> Byte { .init(bitPattern: octet) }
    }

    extension `Coder Refusal Tests` {
        @Test(
            .tags(.`rule quoted-string`),
            arguments: [
                ("a", .expectedOpenQuote),
                ("\"a", .unexpectedEndOfInput),
                ("\"a\\", .unexpectedEndOfInput),
                ("\"\\\u{1}\"", .invalidEscapeSequence),
                ("\"\u{1}\"", .invalidCharacter(byte(0x01))),
                ("\"\u{7F}\"", .invalidCharacter(byte(0x7F))),
            ] as [(String, HTTP.QuotedString.Error)]
        )
        func `a quoted string says why it is refused`(_ text: String, _ error: HTTP.QuotedString.Error) {
            var input = Self.bytes(text)[...]
            #expect(throws: error) { try HTTP.QuotedString.coder.parse(&input) }
        }

        @Test
        func `a quoted string of octets that are no UTF-8 is refused`() {
            var input = [0x22, 0xFF, 0x22].map(Self.byte)[...]
            #expect(throws: HTTP.QuotedString.Error.invalidEncoding) { try HTTP.QuotedString.coder.parse(&input) }
        }

        @Test
        func `text with a control character is not written as a quoted string`() {
            #expect(throws: HTTP.QuotedString.Error.invalidCharacter(Self.byte(0x0A))) {
                var buffer: [Byte] = []
                try HTTP.QuotedString.coder.serialize("a\n", into: &buffer)
            }
        }

        @Test
        func `an empty token is not written`() {
            #expect(throws: HTTP.Token.Error.empty) {
                var buffer: [Byte] = []
                try HTTP.Token.coder.serialize(HTTP.Token(unchecked: ""), into: &buffer)
            }
        }

        @Test(
            .tags(.`section 5.6.6`, .`rule parameter`, .`rule parameter-name`, .`rule parameter-value`, .`rule parameters`),
            arguments: [
                ("=b", .expectedName(.empty)),
                ("a", .expectedEquals),
                ("a=", .invalidValue(.expectedOpenQuote)),
                ("a=\"b", .invalidValue(.unexpectedEndOfInput)),
            ] as [(String, HTTP.Parameter.Error)]
        )
        func `a parameter says why it is refused`(_ text: String, _ error: HTTP.Parameter.Error) {
            var input = Self.bytes(text)[...]
            #expect(throws: error) { try HTTP.Parameter.coder.parse(&input) }
        }

        @Test
        func `a parameter value with a control character is not written`() {
            #expect(throws: HTTP.Parameter.Error.invalidValue(.invalidCharacter(Self.byte(0x0A)))) {
                var buffer: [Byte] = []
                try HTTP.Parameter.coder.serialize(.init(name: HTTP.Token(unchecked: "a"), value: "\n"), into: &buffer)
            }
        }

        @Test(
            arguments: [
                ("/b", .expectedType(.empty)),
                ("a", .expectedSlash),
                ("a/", .expectedSubtype(.empty)),
                ("*/b", .wildcard),
                ("a/b;c", .invalidParameter(.expectedEquals)),
            ] as [(String, HTTP.MediaRange.Error)]
        )
        func `a media range says why it is refused`(_ text: String, _ error: HTTP.MediaRange.Error) {
            var input = Self.bytes(text)[...]
            #expect(throws: error) { try HTTP.MediaRange.coder.parse(&input) }
        }

        @Test
        func `a token that is no media type name makes no media range`() {
            #expect(HTTP.MediaRange.parse("%/b") == nil)
            #expect(HTTP.MediaRange.parse("a/%") == nil)
        }

        @Test
        func `a media range that cannot be written has no media type preference`() throws {
            var range = try #require(HTTP.MediaRange.parse("a/b;c=d"))
            range.parameters = range.parameters.map { .init(name: $0.name, value: "\n") }
            #expect(throws: HTTP.Negotiation.MediaTypePreference.Error.self) {
                var buffer: [Byte] = []
                try HTTP.Negotiation.MediaTypePreference.coder.serialize(.init(range: range), into: &buffer)
            }
        }

        @Test
        func `a media type preference is written with its weight, and without when that is 1`() throws {
            let half = try #require(HTTP.Negotiation.QualityValue(500))
            var buffer: [Byte] = []
            try HTTP.Negotiation.MediaTypePreference.coder.serialize(.init(range: .any, quality: half), into: &buffer)
            #expect(Self.text(buffer) == "*/*;q=0.5")
            buffer = []
            try HTTP.Negotiation.MediaTypePreference.coder.serialize(.init(range: .any), into: &buffer)
            #expect(Self.text(buffer) == "*/*")
        }

        @Test(.tags(.`section 12.4.2`, .`rule qvalue`, .`rule weight`))
        func `a weighted value is written with its weight, and without when that is 1`() throws {
            let weighted = HTTP.Negotiation.Weighted(HTTP.Token.coder)
            let half = try #require(HTTP.Negotiation.QualityValue(500))
            let token = try HTTP.Token("gzip")
            var buffer: [Byte] = []
            try weighted.serialize((value: token, quality: half), into: &buffer)
            #expect(Self.text(buffer) == "gzip;q=0.5")
            buffer = []
            try weighted.serialize((value: token, quality: .default), into: &buffer)
            #expect(Self.text(buffer) == "gzip")
            #expect(throws: (any Swift.Error).self) {
                var buffer: [Byte] = []
                try weighted.serialize((value: HTTP.Token(unchecked: ""), quality: half), into: &buffer)
            }
        }

        @Test
        func `a value followed by a parameter that is no weight is refused`() {
            var input = Self.bytes("gzip;level=1")[...]
            #expect(throws: (any Swift.Error).self) { try HTTP.Negotiation.Weighted(HTTP.Token.coder).parse(&input) }
            #expect(Self.text(Array(input)) == ";level=1")
        }

        @Test(.tags(.`section 12.4.2`, .`rule qvalue`, .`rule weight`))
        func `every quality is read as it is written`() {
            for thousandths in 0...1000 {
                let quality = HTTP.Negotiation.QualityValue(thousandths)
                #expect(quality.flatMap { HTTP.Negotiation.QualityValue.parse($0.description) } == quality)
            }
        }

        @Test(.tags(.`section 12.4.2`, .`rule qvalue`, .`rule weight`), arguments: ["", "2", "x", "1.001", "1.5", "0.1234", "0.5x", ".5"])
        func `text outside the grammar is no quality`(_ text: String) {
            #expect(HTTP.Negotiation.QualityValue.parse(text) == nil)
        }

        @Test
        func `a list whose element cannot be written is not written`() {
            let list = HTTP.Field.Value.List(HTTP.Token.coder)
            #expect(throws: (any Swift.Error).self) {
                var buffer: [Byte] = []
                try list.serialize([HTTP.Token(unchecked: "a"), HTTP.Token(unchecked: "")], into: &buffer)
            }
        }

        @Test(.tags(.`section 5.6.1`, .`section 5.6.1.1`))
        func `the elements of a list are written with a comma and a space between them`() throws {
            var buffer: [Byte] = []
            try HTTP.Field.Value.List(HTTP.Token.coder).serialize(["a", "b", "c"].map(HTTP.Token.init(unchecked:)), into: &buffer)
            #expect(Self.text(buffer) == "a, b, c")
        }

        @Test
        func `a directive without a value, or with an unreadable one, has none`() throws {
            let directives = HTTP.Field.Value.directives(in: "no-store, max-age=5, private=\"a b\"")
            #expect(directives.map(\.name) == ["no-store", "max-age", "private"])
            #expect(directives.map(\.value) == [nil, "5", "a b"])
            var input = Self.bytes("a=@")[...]
            let coder = HTTP.Field.Value.Directive.Coder<ArraySlice<Byte>, [Byte]>()
            #expect(try coder.parse(&input).value == nil)
            #expect(Self.text(Array(input)) == "=@")
        }

        @Test
        func `a directive value is written as a token when it can, else quoted, else refused`() throws {
            let coder = HTTP.Field.Value.Directive.Coder<ArraySlice<Byte>, [Byte]>()
            let written = try [("a", nil), ("a", "5"), ("a", "b c"), ("a", "")].map { (output: (String, String?)) in
                var buffer: [Byte] = []
                try coder.serialize((name: output.0, value: output.1), into: &buffer)
                return Self.text(buffer)
            }
            #expect(written == ["a", "a=5", "a=\"b c\"", "a=\"\""])
            #expect(throws: HTTP.Token.Error.invalidCharacter(0x0A)) {
                var buffer: [Byte] = []
                try coder.serialize((name: "a", value: "\n"), into: &buffer)
            }
        }

        @Test
        func `an entity tag with a space is not written`() {
            #expect(throws: HTTP.Representation.Validator.EntityTag.Error.expectedOpaqueTag(.invalidCharacter(Self.byte(0x20)))) {
                var buffer: [Byte] = []
                try HTTP.Representation.Validator.EntityTag.coder.serialize(.strong("a b"), into: &buffer)
            }
        }

        @Test
        func `text that is no entity tag makes none`() {
            #expect(HTTP.Representation.Validator.EntityTag("a") == nil)
            #expect(HTTP.Representation.Validator.EntityTag("\"a\" b") == nil)
            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode([HTTP.Representation.Validator.EntityTag].self, from: Data("[\"a\"]".utf8))
            }
        }

        @Test
        func `a Vary without a field name is none`() {
            #expect(HTTP.Negotiation.Vary("") == nil)
            #expect(HTTP.Negotiation.Vary(",") == nil)
            #expect(HTTP.Negotiation.Vary(" * ") == .all)
        }
    }

    extension `Coder Refusal Tests` {
        @Test
        func `challenges, credentials and parameters that go on after their end are none`() {
            #expect(HTTP.Authentication.Challenge.parse("Basic a=b c") == nil)
            #expect(HTTP.Authentication.Challenge.parse("") == nil)
            #expect(HTTP.Authentication.Credentials.parse("Basic a=b c") == nil)
            #expect(HTTP.Authentication.Credentials.parse("") == nil)
            #expect(HTTP.Authentication.Parameters.parse("a=b c") == nil)
            #expect(HTTP.Authentication.Parameters.parse("a=b, a=c") == nil)
            #expect(HTTP.Authentication.Parameters.parse("a=b ,, c=d")?.elements.count == 2)
            #expect(HTTP.Authentication.Challenge.parse(list: "Basic a=b c") == nil)
        }

        @Test(.tags(.`section 11.1`, .`rule auth-scheme`))
        func `a scheme or a parameter name that is no token is not written`() throws {
            #expect(throws: HTTP.Authentication.Error.unwritable(.invalidCharacter(0x20))) {
                var buffer: [Byte] = []
                try HTTP.Authentication.Challenge.coder.serialize(.init(scheme: .init("a b")), into: &buffer)
            }
            let parameters = try HTTP.Authentication.Parameters([.init(name: HTTP.Token(unchecked: ""), value: "a")])
            #expect(throws: HTTP.Authentication.Error.unwritable(.empty)) {
                var buffer: [Byte] = []
                try HTTP.Authentication.Parameters.coder.serialize(parameters, into: &buffer)
            }
        }

        @Test
        func `a bearer token and a parameter name outside the grammar are refused`() {
            #expect(throws: HTTP.Authentication.Credentials.Error.invalidToken68(.invalidCharacter(0x20))) {
                try HTTP.Authentication.Credentials.bearer("a b")
            }
            #expect(throws: HTTP.Authentication.Parameters.Error.invalidName(.empty)) {
                try HTTP.Authentication.Parameters(["": "a"])
            }
        }

        @Test(arguments: ["[[\"a\"]]", "[[\"a\", \"b\", \"c\"]]", "[[\"a b\", \"c\"]]", "[[\"a\", \"b\"], [\"A\", \"c\"]]"])
        func `stored parameters that are no parameters are refused`(_ text: String) {
            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode(HTTP.Authentication.Parameters.self, from: Data(text.utf8))
            }
        }

        @Test
        func `a stored token68 outside the grammar is refused`() {
            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode([HTTP.Authentication.Token68].self, from: Data("[\"a b\"]".utf8))
            }
        }
    }

    extension `Coder Refusal Tests` {
        @Test
        func `a request for ranges without If-Range proceeds`() {
            let request = HTTP.Message.Request<Never>(
                method: .get,
                target: .asterisk,
                headers: [.init(name: .range, value: .init(unchecked: "bytes=0-1"))]
            )
            #expect(HTTP.Precondition.evaluate(request, against: nil) == .proceed)
        }

        @Test
        func `a condition on the entity tag or the date of what has none`() {
            let bare = HTTP.Precondition.Selected(entityTag: nil, modification: nil)
            #expect(!HTTP.Precondition.ifMatch(.listed([.strong("a")])).evaluate(against: bare))
            #expect(HTTP.Precondition.ifNoneMatch(.listed([.strong("a")])).evaluate(against: bare))
            #expect(HTTP.Precondition.ifModifiedSince(.init(secondsSinceEpoch: 0)).evaluate(against: bare))
        }
    }

    extension `Coder Refusal Tests` {
        static func rest<Value: Coding>(_ text: String, after coder: Value) -> String where Value.Input == ArraySlice<Byte> {
            var input = bytes(text)[...]
            do { _ = try coder.parse(&input) } catch {}
            return Self.text(Array(input))
        }

        @Test(arguments: ["", "x", "2", "0.1234", "1.5", "1.001"])
        func `a refused quality leaves its text unread`(_ text: String) {
            #expect(Self.rest(text, after: HTTP.Negotiation.QualityValue.coder) == text)
        }

        @Test
        func `a quality leaves what follows it unread`() {
            #expect(Self.rest("1;a", after: HTTP.Negotiation.QualityValue.coder) == ";a")
            #expect(Self.rest("0.5;a", after: HTTP.Negotiation.QualityValue.coder) == ";a")
        }

        @Test(arguments: ["a", " a", " \"a b\"", " \"a", " W/a"])
        func `a refused entity tag leaves its text unread`(_ text: String) {
            #expect(Self.rest(text, after: HTTP.Representation.Validator.EntityTag.coder) == text)
        }

        @Test
        func `an entity tag may stand between white space`() {
            #expect(HTTP.Representation.Validator.EntityTag.parse(" \"a\"\t") == .strong("a"))
        }

        @Test
        func `text without an opening quote stays unread by the quoted string`() {
            #expect(Self.rest("a", after: HTTP.QuotedString.coder) == "a")
        }

        @Test
        func `a token68 leaves the white space after it unread`() {
            #expect(Self.rest("Bearer abc= ", after: HTTP.Authentication.Credentials.coder) == " ")
        }

        @Test
        func `credentials and a list of challenges with a name that is no token are not written`() throws {
            let named = try HTTP.Authentication.Parameters([.init(name: HTTP.Token(unchecked: "a b"), value: "c")])
            let error = HTTP.Authentication.Error.unwritable(.invalidCharacter(0x20))
            #expect(throws: error) {
                var buffer: [Byte] = []
                try HTTP.Authentication.Credentials.coder.serialize(.init(scheme: .basic, parameters: named), into: &buffer)
            }
            #expect(throws: error) {
                var buffer: [Byte] = []
                try HTTP.Authentication.Challenge.List.coder.serialize([.init(scheme: .init("a b"))], into: &buffer)
            }
        }

        @Test
        func `a list may begin with commas, and stops before a delimiter whose element is rejected`() throws {
            #expect(HTTP.Field.Value.tokens(in: " , a, ,b ") == ["a", "b"])
            var input = Self.bytes("a, /")[...]
            let list = HTTP.Field.Value.List(HTTP.Token.coder, rejected: { $0 == .empty })
            #expect(try list.parse(&input).map(\.rawValue) == ["a"])
            #expect(Self.text(Array(input)) == ", /")
        }

        @Test(.tags(.`section 5.6.3`, .`section 12.4.2`, .`rule OWS`, .`rule RWS`, .`rule qvalue`, .`rule weight`))
        func `white space may stand before a weight and around the equals sign of a directive`() throws {
            var input = Self.bytes("gzip ;q=0.5")[...]
            #expect(try HTTP.Negotiation.Weighted(HTTP.Token.coder).parse(&input).quality.thousandths == 500)
            #expect(HTTP.Field.Value.directives(in: "a = b").map(\.value) == ["b"])
        }

        @Test
        func `a directive with a broken quoted string has no value`() throws {
            var input = Self.bytes("a=\"b\u{1}c")[...]
            let coder = HTTP.Field.Value.Directive.Coder<ArraySlice<Byte>, [Byte]>()
            #expect(try coder.parse(&input).value == nil)
        }

        @Test(.tags(.`section 5.6.3`, .`rule OWS`, .`rule RWS`))
        func `white space, a delimiter and a weight are written as their coders state`() throws {
            var buffer: [Byte] = []
            HTTP.OWS.Coder<ArraySlice<Byte>, [Byte]>(canonical: Self.bytes(" ")).serialize((), into: &buffer)
            try HTTP.Field.Value.Delimiter.Coder<ArraySlice<Byte>, [Byte]>().serialize((), into: &buffer)
            try HTTP.Negotiation.Weight.Coder<ArraySlice<Byte>, [Byte]>().serialize(.zero, into: &buffer)
            #expect(Self.text(buffer) == " , ;q=0")
        }

        @Test
        func `If-Modified-Since proceeds with what was modified after it`() {
            let moment = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_000)
            let selected = HTTP.Precondition.Selected(entityTag: nil, modification: .init(moment: moment, now: moment))
            #expect(HTTP.Precondition.ifModifiedSince(.init(secondsSinceEpoch: 999)).evaluate(against: selected))
            #expect(!HTTP.Precondition.ifModifiedSince(moment).evaluate(against: selected))
        }
    }
#endif
