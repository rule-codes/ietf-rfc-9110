#if Coder
    import Foundation
    import IETF_RFC_9110
    import Testing

    @Suite
    struct `HTTP.Representation.Encoding.Coder Tests` {

        @Test(.timeLimit(.minutes(1)))
        func `Parse single encoding`() async throws {
            let encodings = HTTP.Representation.Encoding.parse("gzip")

            #expect(encodings.count == 1)
            #expect(encodings[0] == .gzip)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Parse multiple encodings`() async throws {
            let encodings = HTTP.Representation.Encoding.parse("gzip, deflate")

            #expect(encodings.count == 2)
            #expect(encodings[0] == .gzip)
            #expect(encodings[1] == .deflate)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Parse with whitespace`() async throws {
            let encodings = HTTP.Representation.Encoding.parse(" gzip ,  br  ")

            #expect(encodings.count == 2)
            #expect(encodings[0] == .gzip)
            #expect(encodings[1] == .brotli)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Parse empty string`() async throws {
            let encodings = HTTP.Representation.Encoding.parse("")

            #expect(encodings.isEmpty)
        }

    }
    extension `HTTP.Representation.Encoding.Coder Tests` {
        @Test
        func `a language list is read token by token`() {
            #expect(HTTP.Representation.Language.parse("en, ,NL") == [.english, .dutch])
            #expect(HTTP.Representation.Language.parse("@").isEmpty)
        }
    }
#endif
