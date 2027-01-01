#if Byteranges
    import Byte
    import IETF_RFC_2046
    import IETF_RFC_9110
    import IETF_RFC_9110_Byteranges
    import Testing

    private typealias Byteranges = IETF.RFC.`9110`.Range.Byteranges

    @Suite struct `HTTP.Range.Byteranges Tests` {
        private let boundary: IETF.RFC.`2046`.Boundary

        init() throws {
            boundary = try IETF.RFC.`2046`.Boundary("THIS_STRING_SEPARATES")
        }

        private let example = """
            --THIS_STRING_SEPARATES\r
            Content-Type: application/pdf\r
            Content-Range: bytes 500-999/8000\r
            \r
            ...the first range...\r
            --THIS_STRING_SEPARATES\r
            Content-Type: application/pdf\r
            Content-Range: bytes 7000-7999/8000\r
            \r
            ...the second range\r
            --THIS_STRING_SEPARATES--
            """

        @Test(.tags(.`section 15.3.7.2`)) func `15.3.7.2 the example is read and written back`() throws {
            let read = try Byteranges(reading: .init(utf8: example), boundary: boundary)
            #expect(read.parts.count == 2)
            #expect(read.parts.first?.range == .init(positions: 500...999, completeLength: 8000))
            #expect(read.parts.last?.range == .init(positions: 7000...7999, completeLength: 8000))
            #expect(read.parts.first?.contentType?.text == "application/pdf")
            #expect(read.parts.last?.content == .init(utf8: "...the second range"))
            let written = try read.content(boundary: boundary)
            #expect(String(decoding: written.map(\.bitPattern), as: UTF8.self).hasPrefix(example))
            #expect(try Byteranges(reading: written, boundary: boundary) == read)
        }

        @Test(.tags(.`section 14.6`)) func `14.6 the example with another range unit keeps its Content-Range as sent`() throws {
            let text = """
                --THIS_STRING_SEPARATES\r
                Content-Type: video/example\r
                Content-Range: exampleunit 1.2-4.3/25\r
                \r
                ...the first range...\r
                --THIS_STRING_SEPARATES\r
                Content-Type: video/example\r
                Content-Range: exampleunit 11.2-14.3/25\r
                \r
                ...the second range\r
                --THIS_STRING_SEPARATES--
                """
            let read = try Byteranges(reading: .init(utf8: text), boundary: boundary)
            #expect(read.parts.map(\.contentRange.text) == ["exampleunit 1.2-4.3/25", "exampleunit 11.2-14.3/25"])
            #expect(read.parts.first?.range == nil)
        }

        @Test func `14.6 a part writes its media type and content range as field values`() {
            let part = Byteranges.Part(
                contentType: Byteranges.mediaType(boundary: boundary),
                range: .init(unsatisfied: 8000),
                content: []
            )
            #expect(part.contentType?.text == "multipart/byteranges; boundary=THIS_STRING_SEPARATES")
            #expect(part.contentRange.text == "bytes */8000")
        }

        @Test(.tags(.`section 14.6`)) func `14.6 the media type names the boundary`() {
            #expect(
                Byteranges.mediaType(boundary: boundary).description
                    == "multipart/byteranges; boundary=THIS_STRING_SEPARATES"
            )
        }

        @Test(.tags(.`section 14.6`)) func `14.6 content that holds the boundary is not written, and a part needs a Content-Range`() throws {
            let part = Byteranges.Part(
                contentType: nil,
                range: .init(unsatisfied: 1),
                content: .init(utf8: "--THIS_STRING_SEPARATES")
            )
            let held = try #require(Byteranges(parts: [part]))
            #expect(throws: Byteranges.Error.boundaryInContent) { try held.content(boundary: boundary) }
            let bare = "--THIS_STRING_SEPARATES\r\nContent-Type: a/b\r\n\r\nx\r\n--THIS_STRING_SEPARATES--"
            #expect(throws: Byteranges.Error.missingContentRange) {
                try Byteranges(reading: .init(utf8: bare), boundary: boundary)
            }
        }

        @Test func `14.6 content that is no longer than the boundary, or almost holds it, is written`() throws {
            for text in ["", "-", "--THIS_STRING_SEPARATE", "x--THIS_STRING_SEPARATE-"] {
                let part = Byteranges.Part(contentType: nil, range: .init(unsatisfied: 1), content: .init(utf8: text))
                let held = try #require(Byteranges(parts: [part]))
                #expect(try Byteranges(reading: try held.content(boundary: boundary), boundary: boundary) == held)
            }
            for text in ["ab--THIS_STRING_SEPARATESc", "a-b--THIS_STRING_SEPARATES", "---THIS_STRING_SEPARATES"] {
                let part = Byteranges.Part(contentType: nil, range: .init(unsatisfied: 1), content: .init(utf8: text))
                let held = try #require(Byteranges(parts: [part]))
                #expect(throws: Byteranges.Error.boundaryInContent) { try held.content(boundary: boundary) }
            }
        }

        @Test func `14.6 there is no multipart without a part, written or read`() {
            #expect(Byteranges(parts: []) == nil)
            #expect(throws: Byteranges.Error.noPart) {
                try Byteranges(reading: .init(utf8: "--THIS_STRING_SEPARATES--"), boundary: boundary)
            }
        }

        @Test func `14.6 a content type with a line break is not written`() throws {
            let part = Byteranges.Part(
                contentType: IETF.RFC.`9110`.Field.Value(unchecked: "a/b\r\nX: y"),
                contentRange: IETF.RFC.`9110`.Field.Value(unchecked: "bytes */1"),
                content: []
            )
            let held = try #require(Byteranges(parts: [part]))
            #expect(throws: Byteranges.Error.write(.malformedField("Content-Type"))) { try held.content(boundary: boundary) }
        }

        @Test func `14.6 content that ends within a part is refused`() {
            #expect(throws: Byteranges.Error.self) {
                try Byteranges(reading: .init(utf8: "--THIS_STRING_SEPARATES\r\nContent-Range: bytes */1\r\n\r\nx"), boundary: boundary)
            }
        }
    }
#endif
