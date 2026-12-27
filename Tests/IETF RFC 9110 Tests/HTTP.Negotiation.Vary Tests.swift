import Foundation
import Testing

@testable import IETF_RFC_9110

@Suite
struct `HTTP.Negotiation.Vary Tests` {

    @Test(.timeLimit(.minutes(1)))
    func `Vary creation with field names`() async throws {
        let vary = HTTP.Negotiation.Vary(fieldNames: ["Accept-Encoding", "Accept-Language"])

        #expect(vary.fieldNames == ["accept-encoding", "accept-language"])
        #expect(!vary.variesOnAllAspects)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Vary.all - varies on all aspects`() async throws {
        let vary = HTTP.Negotiation.Vary.all

        #expect(vary.fieldNames.isEmpty)
        #expect(vary.variesOnAllAspects)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Header value - field names`() async throws {
        let vary = HTTP.Negotiation.Vary(fieldNames: ["Accept-Encoding", "Accept-Language"])

        #expect(vary.headerValue == "accept-encoding, accept-language")
    }

    @Test(.timeLimit(.minutes(1)))
    func `Header value - all aspects`() async throws {
        let vary = HTTP.Negotiation.Vary.all

        #expect(vary.headerValue == "*")
    }

    @Test(.timeLimit(.minutes(1)))
    func `includes - field name present`() async throws {
        let vary = HTTP.Negotiation.Vary(fieldNames: ["Accept-Encoding", "User-Agent"])

        #expect(vary.includes("Accept-Encoding"))
        #expect(vary.includes("accept-encoding"))
        #expect(vary.includes("User-Agent"))
    }

    @Test(.timeLimit(.minutes(1)))
    func `includes - field name absent`() async throws {
        let vary = HTTP.Negotiation.Vary(fieldNames: ["Accept-Encoding"])

        #expect(!vary.includes("Cookie"))
        #expect(!vary.includes("User-Agent"))
    }

    @Test(.timeLimit(.minutes(1)))
    func `includes - all aspects`() async throws {
        let vary = HTTP.Negotiation.Vary.all

        #expect(vary.includes("Accept-Encoding"))
        #expect(vary.includes("Cookie"))
        #expect(vary.includes("anything"))
    }

    @Test(.timeLimit(.minutes(1)))
    func `matches - same headers`() async throws {
        let vary = HTTP.Negotiation.Vary(fieldNames: ["Accept-Encoding"])

        let result = vary.matches(
            requestHeaders: ["accept-encoding": "gzip"],
            cachedRequestHeaders: ["accept-encoding": "gzip"]
        )

        #expect(result == true)
    }

    @Test(.timeLimit(.minutes(1)))
    func `matches - different headers`() async throws {
        let vary = HTTP.Negotiation.Vary(fieldNames: ["Accept-Encoding"])

        let result = vary.matches(
            requestHeaders: ["accept-encoding": "br"],
            cachedRequestHeaders: ["accept-encoding": "gzip"]
        )

        #expect(result == false)
    }

    @Test(.timeLimit(.minutes(1)))
    func `matches - all aspects never matches`() async throws {
        let vary = HTTP.Negotiation.Vary.all

        let result = vary.matches(
            requestHeaders: ["accept-encoding": "gzip"],
            cachedRequestHeaders: ["accept-encoding": "gzip"]
        )

        #expect(result == false)
    }

    @Test(.timeLimit(.minutes(1)))
    func `matches - multiple fields`() async throws {
        let vary = HTTP.Negotiation.Vary(fieldNames: ["Accept-Encoding", "User-Agent"])

        let result1 = vary.matches(
            requestHeaders: ["accept-encoding": "gzip", "user-agent": "Mozilla"],
            cachedRequestHeaders: ["accept-encoding": "gzip", "user-agent": "Mozilla"]
        )
        #expect(result1 == true)

        let result2 = vary.matches(
            requestHeaders: ["accept-encoding": "gzip", "user-agent": "Chrome"],
            cachedRequestHeaders: ["accept-encoding": "gzip", "user-agent": "Mozilla"]
        )
        #expect(result2 == false)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Equality`() async throws {
        let vary1 = HTTP.Negotiation.Vary(fieldNames: ["Accept-Encoding"])
        let vary2 = HTTP.Negotiation.Vary(fieldNames: ["Accept-Encoding"])
        let vary3 = HTTP.Negotiation.Vary(fieldNames: ["User-Agent"])
        let vary4 = HTTP.Negotiation.Vary.all

        #expect(vary1 == vary2)
        #expect(vary1 != vary3)
        #expect(vary1 != vary4)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Hashable`() async throws {
        var set: Set<HTTP.Negotiation.Vary> = []

        set.insert(HTTP.Negotiation.Vary(fieldNames: ["Accept-Encoding"]))
        set.insert(HTTP.Negotiation.Vary(fieldNames: ["Accept-Encoding"]))
        set.insert(HTTP.Negotiation.Vary(fieldNames: ["User-Agent"]))
        set.insert(HTTP.Negotiation.Vary.all)

        #expect(set.count == 3)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Codable`() async throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        let vary = HTTP.Negotiation.Vary(fieldNames: ["Accept-Encoding", "User-Agent"])
        let encoded = try encoder.encode(vary)
        let decoded = try decoder.decode(HTTP.Negotiation.Vary.self, from: encoded)

        #expect(decoded == vary)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Description`() async throws {
        let vary = HTTP.Negotiation.Vary(fieldNames: ["Accept-Encoding"])

        #expect(vary.description == "accept-encoding")
    }

    @Test(.timeLimit(.minutes(1)))
    func `ExpressibleByArrayLiteral`() async throws {
        let vary: HTTP.Negotiation.Vary = ["Accept-Encoding", "User-Agent"]

        #expect(vary.fieldNames == ["accept-encoding", "user-agent"])
    }
}

extension `HTTP.Negotiation.Vary Tests` {
    @Test
    func `matches - field names are compared without case`() {
        let vary: HTTP.Negotiation.Vary = ["Accept-Encoding"]
        #expect(!vary.matches(requestHeaders: ["Accept-Encoding": "br"], cachedRequestHeaders: ["Accept-Encoding": "gzip"]))
        #expect(vary.matches(requestHeaders: ["Accept-Encoding": "br"], cachedRequestHeaders: ["accept-encoding": "br"]))
        #expect(!vary.matches(requestHeaders: ["ACCEPT-ENCODING": "br"], cachedRequestHeaders: [:]))
    }
}
