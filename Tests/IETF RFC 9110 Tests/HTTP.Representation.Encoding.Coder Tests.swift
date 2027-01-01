#if Coder
    import Foundation
    import IETF_RFC_9110
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite
    struct `HTTP.Representation.Encoding.Coder Tests` {

        @Test(.hang)
        func `Parse single encoding`() async throws {
            let encodings = HTTP.Representation.Encoding.parse("gzip")

            #expect(encodings.count == 1)
            #expect(encodings[0] == .gzip)
        }

        @Test(.tags(.`section 8.4`, .`rule Content-Encoding`), .hang)
        func `Parse multiple encodings`() async throws {
            let encodings = HTTP.Representation.Encoding.parse("gzip, deflate")

            #expect(encodings.count == 2)
            #expect(encodings[0] == .gzip)
            #expect(encodings[1] == .deflate)
        }

        @Test(.hang)
        func `Parse with whitespace`() async throws {
            let encodings = HTTP.Representation.Encoding.parse(" gzip ,  br  ")

            #expect(encodings.count == 2)
            #expect(encodings[0] == .gzip)
            #expect(encodings[1] == .brotli)
        }

        @Test(.hang)
        func `Parse empty string`() async throws {
            let encodings = HTTP.Representation.Encoding.parse("")

            #expect(encodings.isEmpty)
        }

    }
    extension `HTTP.Representation.Encoding.Coder Tests` {
        @Test(.tags(.`section 8.5`, .`rule Content-Language`))
        func `a language list is read token by token`() {
            #expect(HTTP.Representation.Language.parse("en, ,NL") == [.english, .dutch])
            #expect(HTTP.Representation.Language.parse("@").isEmpty)
        }
    }
#endif
