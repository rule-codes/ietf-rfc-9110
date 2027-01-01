import Byte
import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Field.Value Tests` {
    static func octets(_ patterns: UInt8...) -> [Byte] { patterns.map(Byte.init(bitPattern:)) }

    static func isForbidden(_ octet: UInt8) -> Bool { (octet < 0x20 && octet != 0x09) || octet == 0x7F }

    static func isUnsafe(_ octet: UInt8) -> Bool { [0x00, 0x0A, 0x0D].contains(octet) }

    static func isWhitespace(_ octet: UInt8) -> Bool { [0x09, 0x20].contains(octet) }
}

extension `HTTP.Field.Value Tests` {
    @Test(.tags(.`section 5.5`, .`rule field-content`, .`rule field-value`, .`rule field-vchar`), arguments: UInt8.min...UInt8.max)
    func `each octet alone is kept, dropped as white space or refused`(_ octet: UInt8) throws {
        let bytes = Self.octets(octet)
        if Self.isForbidden(octet) {
            #expect(throws: HTTP.Field.Error.self) { try HTTP.Field.Value(bytes) }
            #expect(HTTP.Field.Value(received: bytes).bytes == (Self.isUnsafe(octet) ? [] : bytes))
        } else {
            let kept = Self.isWhitespace(octet) ? [] : bytes
            #expect(try HTTP.Field.Value(bytes).bytes == kept)
            #expect(HTTP.Field.Value(received: bytes).bytes == kept)
        }
    }

    @Test(.tags(.`section 5.5`, .`rule field-content`, .`rule field-value`, .`rule field-vchar`, .`rule obs-text`), arguments: UInt8.min...UInt8.max)
    func `each octet in the middle is kept or refused`(_ octet: UInt8) throws {
        let bytes = Self.octets(0x61, octet, 0x62)
        if Self.isForbidden(octet) {
            #expect(throws: HTTP.Field.Error.self) { try HTTP.Field.Value(bytes) }
            #expect(HTTP.Field.Value(received: bytes).bytes == (Self.isUnsafe(octet) ? Self.octets(0x61, 0x20, 0x62) : bytes))
        } else {
            #expect(try HTTP.Field.Value(bytes).bytes == bytes)
            #expect(HTTP.Field.Value(received: bytes).bytes == bytes)
        }
    }

    @Test(arguments: ["\u{0}", "\r", "\n", "\r\n"], ["", "a"])
    func `text with NUL, CR or LF is refused`(forbidden: String, around: String) {
        #expect(throws: HTTP.Field.Error.self) { try HTTP.Field.Value(around + forbidden + around) }
    }

    @Test(
        arguments: [
            ([0x0D], "Header field value contains CR (carriage return) character, forbidden by RFC 9110 §5.5"),
            ([0x0A], "Header field value contains LF (line feed) character, forbidden by RFC 9110 §5.5"),
            ([0x00], "Header field value contains NUL character, forbidden by RFC 9110 §5.5"),
            ([0x7F], "Header field value contains a control character, forbidden by RFC 9110 §5.5"),
        ] as [([UInt8], String)]
    )
    func `a refusal names the octet it met`(octets: [UInt8], reason: String) {
        let text = String(decoding: octets, as: UTF8.self)
        #expect(throws: HTTP.Field.Error.invalidFieldValue(value: text, reason: reason)) { try HTTP.Field.Value(text) }
        #expect(throws: HTTP.Field.Error.invalidFieldValue(value: text, reason: reason)) {
            try HTTP.Field.Value(octets.map(Byte.init(bitPattern:)))
        }
    }

    @Test(.tags(.`section 5.5`, .`rule field-content`, .`rule field-value`, .`rule field-vchar`))
    func `a received value has a space in the place of each forbidden octet`() {
        let value = HTTP.Field.Value(received: Self.octets(0x0A, 0x61, 0x0D, 0x0A, 0x00, 0x62, 0x00))
        #expect(value.text == "a   b")
    }

    @Test(.tags(.`rule obs-text`))
    func `octets that are not UTF-8 come back as they came`() throws {
        let bytes = Self.octets(0x63, 0x61, 0x66, 0xE9, 0xFF)
        let value = try HTTP.Field.Value(bytes)
        #expect(value.bytes == bytes)
        #expect(!value.isText)
        #expect(value.text == "caf\u{FFFD}\u{FFFD}")
        #expect(value.description == value.text)
        #expect(HTTP.Field.Value(received: bytes) == value)
    }

    @Test
    func `octets that are UTF-8 are text, a written replacement character too`() throws {
        let value = try HTTP.Field.Value(Self.octets(0x63, 0xC3, 0xA9, 0xEF, 0xBF, 0xBD))
        #expect(value.isText)
        #expect(value.text == "c\u{E9}\u{FFFD}")
        #expect(value == (try HTTP.Field.Value("c\u{E9}\u{FFFD}")))
    }

    @Test(arguments: ["a b", " a b", "a b ", "\t a b \t"])
    func `white space at the ends is no part of the value`(_ text: String) throws {
        #expect(try HTTP.Field.Value(text).text == "a b")
        #expect(try HTTP.Field.Value([Byte](utf8: text)).text == "a b")
        #expect(HTTP.Field.Value(received: [Byte](utf8: text)).text == "a b")
    }

    @Test(arguments: ["", " ", "\t \t"])
    func `a value of white space alone is empty`(_ text: String) throws {
        #expect(try HTTP.Field.Value(text).bytes.isEmpty)
        #expect(try HTTP.Field.Value([Byte](utf8: text)).bytes.isEmpty)
    }

    @Test
    func `a combining mark after white space at the start does not hold the white space`() throws {
        #expect(try HTTP.Field.Value(" \u{301}a").bytes == Self.octets(0xCC, 0x81, 0x61))
    }

    @Test
    func `values are equal and hash alike by their octets`() throws {
        let composed = try HTTP.Field.Value("\u{E9}")
        let decomposed = try HTTP.Field.Value("e\u{301}")
        let latin = try HTTP.Field.Value(Self.octets(0xE9))
        let replaced = try HTTP.Field.Value("\u{FFFD}")
        #expect(composed != decomposed)
        #expect(latin != replaced)
        #expect(replaced != latin)
        #expect(latin == (try HTTP.Field.Value(Self.octets(0x20, 0xE9))))
        #expect(composed == (try HTTP.Field.Value(Self.octets(0xC3, 0xA9))))
        #expect(composed.hashValue == (try HTTP.Field.Value(Self.octets(0xC3, 0xA9))).hashValue)
        #expect(Set([composed, decomposed, latin, replaced, latin]).count == 4)
    }

    @Test(arguments: [[0x61, 0x62], [0x61, 0xFF], []] as [[UInt8]])
    func `a value is written as its octets after what the buffer holds`(octets: [UInt8]) throws {
        let value = try HTTP.Field.Value(octets.map(Byte.init(bitPattern:)))
        var buffer = Self.octets(0x3A)
        value.serialize(into: &buffer)
        #expect(buffer == Self.octets(0x3A) + value.bytes)
        #expect(value.bytes == octets.map(Byte.init(bitPattern:)))
    }

    @Test(arguments: [[0x20, 0x61, 0x09], [0x20, 0xFF, 0x20], [0x00, 0xC0, 0x0A], []] as [[UInt8]])
    func `unchecked octets are kept as they came, white space at the ends included`(octets: [UInt8]) {
        let bytes = octets.map(Byte.init(bitPattern:))
        let value = HTTP.Field.Value(unchecked: bytes)
        #expect(value.bytes == bytes)
        #expect(value.isText == !octets.contains { $0 > 0x7F })
        #expect(value == HTTP.Field.Value(unchecked: bytes.lazy.map(\.self)))
    }

    @Test
    func `unchecked octets that are text equal the same text`() {
        #expect(HTTP.Field.Value(unchecked: Self.octets(0x20, 0xC3, 0xA9)) == HTTP.Field.Value(unchecked: " \u{E9}"))
    }
}

extension `HTTP.Field.Value Tests` {
    @Test(arguments: ["", " ", "\t \t", "a", " a", "a ", "\t a b \t", "é ", " \u{301}a", "a\u{301} "])
    func `white space goes at both ends and nowhere else`(_ text: String) throws {
        let octets = Array(text.utf8)
        var kept = octets[...]
        while let first = kept.first, Self.isWhitespace(first) { kept = kept.dropFirst() }
        while let last = kept.last, Self.isWhitespace(last) { kept = kept.dropLast() }
        let bytes = octets.map(Byte.init(bitPattern:))
        let expected = kept.map(Byte.init(bitPattern:))
        #expect(try HTTP.Field.Value(text).bytes == expected)
        #expect(try HTTP.Field.Value(bytes).bytes == expected)
        #expect(HTTP.Field.Value(received: bytes).bytes == expected)
    }
}
