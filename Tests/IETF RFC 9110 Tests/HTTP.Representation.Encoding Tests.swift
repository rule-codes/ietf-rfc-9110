import Foundation
import Standard_Library_Extensions_Test_Support
import Testing

@testable import IETF_RFC_9110

@Suite
struct `HTTP.Representation.Encoding Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
    @Suite struct Integration {}

    @Test(.tags(.`section 8.4.1`, .`rule content-coding`), .hang)
    func `Standard encodings`() async throws {
        #expect(HTTP.Representation.Encoding.gzip.value == "gzip")
        #expect(HTTP.Representation.Encoding.deflate.value == "deflate")
        #expect(HTTP.Representation.Encoding.compress.value == "compress")
        #expect(HTTP.Representation.Encoding.brotli.value == "br")
        #expect(HTTP.Representation.Encoding.identity.value == "identity")
    }

    @Test(.hang)
    func `Custom encoding`() async throws {
        let custom = HTTP.Representation.Encoding("custom-encoding")

        #expect(custom.value == "custom-encoding")
    }

    @Test(.tags(.`section 8.4.1`, .`rule content-coding`), .hang)
    func `Case insensitive`() async throws {
        let upper = HTTP.Representation.Encoding("GZIP")
        let lower = HTTP.Representation.Encoding("gzip")

        #expect(upper.value == "gzip")
        #expect(lower.value == "gzip")
        #expect(upper == lower)
    }

    @Test(.hang)
    func `Format header - single`() async throws {
        let header = HTTP.Representation.Encoding.formatHeader([.gzip])

        #expect(header == "gzip")
    }

    @Test(.tags(.`section 8.4`, .`rule Content-Encoding`), .hang)
    func `Format header - multiple`() async throws {
        let header = HTTP.Representation.Encoding.formatHeader([.gzip, .deflate, .brotli])

        #expect(header == "gzip, deflate, br")
    }

    @Test(.hang)
    func `Format header - empty`() async throws {
        let header = HTTP.Representation.Encoding.formatHeader([])

        #expect(header.isEmpty)
    }

    @Test(.hang)
    func `Equality`() async throws {
        let gzip1 = HTTP.Representation.Encoding.gzip
        let gzip2 = HTTP.Representation.Encoding("gzip")
        let br = HTTP.Representation.Encoding.brotli

        #expect(gzip1 == gzip2)
        #expect(gzip1 != br)
    }

    @Test(.hang)
    func `Hashable`() async throws {
        var set: Set<HTTP.Representation.Encoding> = []
        set.insert(.gzip)
        set.insert(.gzip)
        set.insert(.brotli)

        #expect(set.count == 2)
    }

    @Test(.hang)
    func `Codable`() async throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        let encoding = HTTP.Representation.Encoding.gzip
        let encoded = try encoder.encode(encoding)
        let decoded = try decoder.decode(HTTP.Representation.Encoding.self, from: encoded)

        #expect(decoded == encoding)
    }

    @Test(.hang)
    func `Description`() async throws {
        #expect(HTTP.Representation.Encoding.gzip.description == "gzip")
        #expect(HTTP.Representation.Encoding.brotli.description == "br")
    }

    @Test(.hang)
    func `String literal`() async throws {
        let gzip: HTTP.Representation.Encoding = "gzip"
        let custom: HTTP.Representation.Encoding = "custom"

        #expect(gzip == .gzip)
        #expect(custom.value == "custom")
    }
}
