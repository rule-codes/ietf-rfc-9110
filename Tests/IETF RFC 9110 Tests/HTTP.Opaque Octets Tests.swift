import Byte
import Foundation
import IETF_RFC_9110
import Testing

#if Coder
    import Parser
#endif

@Suite
struct `HTTP.Opaque Octets Tests` {
    static func octets(_ patterns: UInt8...) -> [Byte] { patterns.map(Byte.init(bitPattern:)) }

    static func value(_ patterns: UInt8...) -> HTTP.Field.Value { .init(unchecked: patterns.map(Byte.init(bitPattern:))) }
}

extension `HTTP.Opaque Octets Tests` {
    @Test(.tags(.`section 5.6.4`, .`section 5.6.5`, .`section 8.8.3`, .`rule ctext`, .`rule etagc`, .`rule qdtext`, .`rule quoted-pair`))
    func `a quoted string of Expect and TE is read and written back with its octets`() throws {
        let field = Self.value(0x61, 0x3D, 0x22, 0xE9, 0x22, 0x3B, 0x62, 0x3D, 0x22, 0xE9, 0x22)
        let expect = try #require(HTTP.Expect(field))
        #expect(expect.expectations.first?.octets == Self.octets(0xE9))
        #expect(expect.expectations.first?.parameters.first?.octets == Self.octets(0xE9))
        #expect(HTTP.Field.Value(expect: expect) == field)

        let te = Self.value(0x67, 0x3B, 0x61, 0x3D, 0x22, 0xE9, 0x22)
        #expect(HTTP.Field.Value(te: try #require(HTTP.TE(te))) == te)
    }

    @Test
    func `octets that differ are not the same parameter`() {
        let name = HTTP.Token(unchecked: "a")
        let first = HTTP.Parameter(name: name, octets: Self.octets(0xE9))
        #expect(first != HTTP.Parameter(name: name, octets: Self.octets(0xEA)))
        #expect(first != HTTP.Parameter(name: name, value: "\u{FFFD}"))
        #expect(!first.isText)
        #expect(first.value == "\u{FFFD}")
    }

    @Test
    func `a parameter whose text is set holds the octets of that text`() {
        var parameter = HTTP.Parameter(name: .init(unchecked: "a"), octets: Self.octets(0xE9))
        parameter.value = "b"
        #expect(parameter.isText)
        #expect(parameter.octets == Self.octets(0x62))
    }

    @Test(.tags(.`section 5.6.4`, .`section 5.6.5`, .`section 8.8.3`, .`rule ctext`, .`rule etagc`, .`rule qdtext`, .`rule quoted-pair`))
    func `a comment is read and written back with its octets`() throws {
        let field = Self.value(0x28, 0x61, 0xE9, 0x20, 0x28, 0xFF, 0x29, 0x29)
        let comment = try #require(HTTP.Comment(field))
        #expect(comment.contents.first == .octets(Self.octets(0x61, 0xE9, 0x20)))
        #expect(HTTP.Field.Value(comment: comment) == field)
        #expect(comment != HTTP.Comment(Self.value(0x28, 0x61, 0xEA, 0x20, 0x28, 0xFF, 0x29, 0x29)))

        let via = Self.value(0x31, 0x2E, 0x31, 0x20, 0x61, 0x20, 0x28, 0xE9, 0x29)
        #expect(HTTP.Field.Value(via: try #require(HTTP.Via(via))) == via)
        let products = Self.value(0x61, 0x20, 0x28, 0xE9, 0x29)
        #expect(HTTP.Field.Value(products: try #require(HTTP.Product.Identifiers(products))) == products)
    }
}

#if Coder
    extension `HTTP.Opaque Octets Tests` {
        @Test(.tags(.`section 5.6.4`, .`section 5.6.5`, .`section 8.8.3`, .`rule ctext`, .`rule etagc`, .`rule qdtext`, .`rule quoted-pair`))
        func `a quoted string is read and written back with its octets`() throws {
            var input = Self.octets(0x22, 0x61, 0xE9, 0x5C, 0x22, 0x22)[...]
            let octets = try HTTP.QuotedString.Octets<ArraySlice<Byte>, [Byte]>().parse(&input)
            #expect(octets == Self.octets(0x61, 0xE9, 0x22))
            var buffer: [Byte] = []
            try HTTP.QuotedString.Octets<ArraySlice<Byte>, [Byte]>().serialize(octets, into: &buffer)
            #expect(buffer == Self.octets(0x22, 0x61, 0xE9, 0x5C, 0x22, 0x22))
        }

        @Test(.tags(.`section 5.6.4`, .`section 5.6.5`, .`section 8.8.3`, .`rule ctext`, .`rule etagc`, .`rule qdtext`, .`rule quoted-pair`))
        func `an entity tag is read, compared and written back with its octets`() throws {
            let bytes = Self.octets(0x57, 0x2F, 0x22, 0xE9, 0x22)
            var input = bytes[...]
            let tag = try HTTP.Representation.Validator.EntityTag.coder.parse(&input)
            #expect(tag.octets == Self.octets(0xE9))
            var buffer: [Byte] = []
            try HTTP.Representation.Validator.EntityTag.coder.serialize(tag, into: &buffer)
            #expect(buffer == bytes)
            #expect(HTTP.Field.Value(entityTag: tag).bytes == bytes)
            #expect(HTTP.Representation.Validator.EntityTag.weakCompare(tag, tag))
            #expect(!HTTP.Representation.Validator.EntityTag.weakCompare(tag, .init(octets: Self.octets(0xEA))))
            #expect(!HTTP.Representation.Validator.EntityTag.weakCompare(tag, .strong("\u{FFFD}")))
            #expect(throws: EncodingError.self) { try JSONEncoder().encode([tag]) }
        }

        @Test(arguments: [(0xE9, HTTP.Precondition.Outcome.notModified), (0xEA, .proceed)] as [(UInt8, HTTP.Precondition.Outcome)])
        func `a precondition compares the octets of entity tags`(octet: UInt8, expected: HTTP.Precondition.Outcome) {
            let selected = HTTP.Precondition.Selected(entityTag: .init(octets: Self.octets(0xE9)))
            var request = HTTP.Message.Request<Void>(method: .get, target: .asterisk)
            request.headers = [.init(name: .init(unchecked: "If-None-Match"), value: Self.value(0x22, octet, 0x22))]
            #expect(HTTP.Precondition.evaluate(request, against: selected) == expected)
        }

        @Test
        func `authentication parameters are read and written back with their octets`() throws {
            let bytes = [Byte](utf8: "Digest realm=\"") + Self.octets(0xE9) + [Byte](utf8: "\"")
            var input = bytes[...]
            let challenge = try HTTP.Authentication.Challenge.coder.parse(&input)
            #expect(challenge.parameters.elements.first?.octets == Self.octets(0xE9))
            var buffer: [Byte] = []
            try HTTP.Authentication.Challenge.coder.serialize(challenge, into: &buffer)
            #expect(buffer == bytes)
            #expect(throws: EncodingError.self) { try JSONEncoder().encode(challenge) }
        }

        @Test
        func `a media range refuses a parameter that is not UTF-8`() {
            var input = ([Byte](utf8: "a/b;c=\"") + Self.octets(0xE9) + [Byte](utf8: "\""))[...]
            #expect(throws: HTTP.MediaRange.Error.invalidParameter(.invalidValue(.invalidEncoding))) {
                try HTTP.MediaRange.coder.parse(&input)
            }
        }
    }
#endif

extension `HTTP.Opaque Octets Tests` {
    @Test(
        .tags(
            .`section 7.6.3`,
            .`section 10.1.1`,
            .`section 10.1.5`,
            .`section 10.2.4`,
            .`rule Expect`,
            .`rule Server`,
            .`rule User-Agent`,
            .`rule Via`,
            .`rule expectation`,
            .`rule product`,
            .`rule product-version`,
            .`rule pseudonym`,
            .`rule received-by`,
            .`rule received-protocol`
        )
    )
    func `text of a value with octets that are not UTF-8 shows the replacement character`() throws {
        let expect = try #require(HTTP.Expect(Self.value(0x61, 0x3D, 0x22, 0xE9, 0x22)))
        #expect(expect.expectations.first?.description == "a=\"\u{FFFD}\"")
        let via = try #require(HTTP.Via(Self.value(0x31, 0x2E, 0x31, 0x20, 0x61, 0x20, 0x28, 0xE9, 0x29)))
        #expect(via.members.first?.description == "1.1 a (\u{FFFD})")
        let products = try #require(HTTP.Product.Identifiers(Self.value(0x61, 0x20, 0x28, 0xE9, 0x29)))
        #expect(products.description == "a (\u{FFFD})")
    }

    @Test(
        .tags(
            .`section 11.3`,
            .`section 11.5`,
            .`section 11.6.1`,
            .`section 11.6.3`,
            .`section 11.7.1`,
            .`section 11.7.3`,
            .`rule Authentication-Info`,
            .`rule Proxy-Authenticate`,
            .`rule Proxy-Authentication-Info`,
            .`rule WWW-Authenticate`,
            .`rule challenge`
        )
    )
    func `the header value of authentication shows the replacement character`() throws {
        let realm = HTTP.Parameter(name: .init(unchecked: "realm"), octets: Self.octets(0xE9))
        let parameters = try HTTP.Authentication.Parameters([realm])
        #expect(parameters.headerValue == "realm=\"\u{FFFD}\"")
        let challenge = HTTP.Authentication.Challenge(scheme: .basic, parameters: parameters)
        #expect(challenge.headerValue == "Basic realm=\"\u{FFFD}\"")
    }
}

#if Coder
    extension `HTTP.Opaque Octets Tests` {
        @Test
        func `the text coder of a parameter value refuses octets that are not UTF-8`() {
            var input = Self.octets(0x22, 0xE9, 0x22)[...]
            #expect(throws: HTTP.Parameter.Error.invalidValue(.invalidEncoding)) {
                try HTTP.Parameter.Value<ArraySlice<Byte>, [Byte]>().parse(&input)
            }
        }

        @Test(arguments: [("utf-8", "utf-8"), ("API Access", "\"API Access\"")])
        func `the text coder of a parameter value writes a token as it is and quotes any other text`(_ text: String, _ written: String) throws {
            var buffer: [Byte] = []
            try HTTP.Parameter.Value<ArraySlice<Byte>, [Byte]>().serialize(text, into: &buffer)
            #expect(buffer == [Byte](utf8: written))
        }
    }
#endif
