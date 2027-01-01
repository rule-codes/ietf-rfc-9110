import Byte
import Cardinal
import IETF_RFC_5322
import IETF_RFC_9110
import Testing

private typealias Ranges = IETF.RFC.`9110`.Range

@Suite struct `HTTP.Range.Combination Tests` {
    private let tag = IETF.RFC.`9110`.Representation.Validator.entityTag(.strong("v1"))

    private func transfer(
        _ positions: ClosedRange<Cardinal>,
        _ text: String,
        of length: Cardinal? = 10,
        validator: IETF.RFC.`9110`.Representation.Validator? = nil
    ) throws -> Ranges.Transfer {
        let range = try #require(Ranges.Content(positions: positions, completeLength: length))
        return Ranges.Transfer(validator: validator ?? tag, range: range, bytes: .init(utf8: text))
    }

    @Test(.tags(.`section 15.3.7.3`)) func `15.3.7.3 ranges that cover the representation become the whole`() throws {
        let transfers = [try transfer(6...9, "6789"), try transfer(0...3, "0123"), try transfer(2...7, "234567")]
        let headers: HTTP.Message.Headers = [.init(name: .contentLength, value: .init(unchecked: "10"))]
        #expect(Ranges.Combination(transfers) == .complete(.init(utf8: "0123456789"), headers: headers))
    }

    @Test func `15.3.7.3 ranges with a gap stay apart, and the newer bytes are kept`() throws {
        let transfers = [try transfer(0...2, "abc"), try transfer(8...9, "89"), try transfer(1...4, "1234")]
        let joined = [try transfer(0...4, "a1234"), try transfer(8...9, "89")]
        #expect(Ranges.Combination(transfers) == .partial(joined))
    }

    @Test func `15.3.7.3 nothing is combined without the same strong validator`() throws {
        let other = IETF.RFC.`9110`.Representation.Validator.entityTag(.strong("v2"))
        let weak = IETF.RFC.`9110`.Representation.Validator.entityTag(.weak("v1"))
        let differing = [try transfer(0...0, "a"), try transfer(1...1, "b", validator: other)]
        #expect(Ranges.Combination(differing) == nil)
        #expect(Ranges.Combination([try transfer(0...0, "a", validator: weak)]) == nil)
        let lengths = [try transfer(0...0, "a"), try transfer(1...1, "b", of: 11)]
        #expect(Ranges.Combination(lengths) == nil)
        #expect(Ranges.Combination([try transfer(0...1, "a")]) == nil)
        #expect(Ranges.Combination([]) == nil)
    }

    @Test func `14.1.2 the largest positions neither trap nor wrap`() throws {
        let end = Cardinal.max
        let transfers = [try transfer(end...end, "z", of: nil), try transfer(0...0, "a", of: nil)]
        #expect(Ranges.Combination(transfers) == .partial(transfers.reversed()))
    }
}

extension `HTTP.Range.Combination Tests` {
    @Test func `15.3.7.3 a date is no strong validator, and another unit or no positions combine nothing`() throws {
        let date = IETF.RFC.`9110`.Representation.Validator.lastModified(.init(secondsSinceEpoch: 0))
        #expect(Ranges.Combination([try transfer(0...0, "a", validator: date)]) == nil)
        let unit = try #require(Ranges.Unit("x"))
        let other = try #require(Ranges.Content(unit: unit, positions: 0...0, completeLength: 1))
        #expect(Ranges.Combination([.init(validator: tag, range: other, bytes: .init(utf8: "a"))]) == nil)
        #expect(Ranges.Combination([.init(validator: tag, range: .init(unsatisfied: 1), bytes: [])]) == nil)
    }

    @Test func `15.3.7.3 a range beyond the length another states combines nothing`() throws {
        let transfers = [try transfer(0...0, "a", of: 2), try transfer(2...2, "c", of: nil)]
        #expect(Ranges.Combination(transfers) == nil)
    }

    @Test func `15.3.7.3 the newer bytes lie inside the older ones`() throws {
        let transfers = [try transfer(0...5, "abcdef"), try transfer(2...3, "23")]
        #expect(Ranges.Combination(transfers) == .partial([try transfer(0...5, "ab23ef")]))
    }
}

extension `HTTP.Range.Combination Tests` {
    @Test func `15.3.7.3 ranges that touch without a common byte are joined, whichever came first`() throws {
        let (low, high) = (try transfer(0...1, "ab"), try transfer(2...3, "cd"))
        let joined = IETF.RFC.`9110`.Range.Combination.partial([try transfer(0...3, "abcd")])
        #expect(Ranges.Combination([low, high]) == joined)
        #expect(Ranges.Combination([high, low]) == joined)
    }
}

extension `HTTP.Range.Combination Tests` {
    private func field(_ name: String, _ value: String) throws -> HTTP.Field {
        try HTTP.Field(name: name, value: value)
    }

    private func response(
        _ positions: ClosedRange<Cardinal>,
        _ status: HTTP.Status,
        _ headers: [HTTP.Field],
        of length: Cardinal = 4
    ) throws -> Ranges.Transfer {
        let range = try #require(Ranges.Content(positions: positions, completeLength: length))
        let bytes = [Byte](utf8: String("abcdefgh".dropFirst(Int(clamping: positions.lowerBound)).prefix(Int(clamping: positions.upperBound) - Int(clamping: positions.lowerBound) + 1)))
        return .init(validator: tag, range: range, bytes: bytes, status: status, headers: .init(headers))
    }

    private func headers(_ combination: Ranges.Combination?) throws -> HTTP.Message.Headers {
        switch try #require(combination) {
        case .complete(_, let headers), .partial(_, let headers): headers
        }
    }

    @Test(.tags(.`section 15.3.7.3`)) func `15.3.7.3 an incomplete 200 that is newest gives its fields`() throws {
        let stored = try response(2...3, .partialContent, [try field("A", "old"), try field("Content-Range", "bytes 2-3/4")])
        let newest = try response(0...0, .ok, [try field("A", "new"), try field("Content-Length", "4")])
        #expect(try headers(Ranges.Combination([stored, newest])) == .init([try field("A", "new"), try field("Content-Length", "4")]))
    }

    @Test(.tags(.`section 15.3.7.3`)) func `15.3.7.3 a 206 that is newest keeps the fields of the newest stored 200`() throws {
        let older = try response(0...0, .ok, [try field("A", "older")])
        let stored = try response(0...0, .ok, [try field("A", "stored"), try field("Content-Length", "4")])
        let partial = try response(1...1, .partialContent, [try field("A", "partial")])
        let newest = try response(2...2, .partialContent, [try field("A", "new"), try field("B", "new")])
        #expect(
            try headers(Ranges.Combination([older, stored, partial, newest]))
                == .init([try field("A", "stored"), try field("Content-Length", "4")])
        )
    }

    @Test(.tags(.`section 15.3.7.3`)) func `15.3.7.3 a 206 over stored 206 responses replaces their fields, but not by Content-Range`() throws {
        let older = try response(0...0, .partialContent, [try field("A", "older")])
        let stored = try response(
            1...1,
            .partialContent,
            [try field("A", "1"), try field("A", "2"), try field("B", "stored"), try field("Content-Length", "1")]
        )
        let newest = try response(2...2, .partialContent, [try field("A", "new"), try field("Content-Range", "bytes 2-2/4")])
        #expect(
            try headers(Ranges.Combination([older, stored, newest]))
                == .init([try field("B", "stored"), try field("A", "new")])
        )
    }

    @Test(.tags(.`section 15.3.7.3`)) func `15.3.7.3 a whole representation has its complete length and no Content-Range`() throws {
        let stored = try response(0...1, .partialContent, [try field("Content-Length", "2"), try field("Content-Range", "bytes 0-1/4")])
        let newest = try response(2...3, .partialContent, [try field("Content-Length", "2"), try field("Content-Range", "bytes 2-3/4")])
        #expect(
            Ranges.Combination([stored, newest])
                == .complete(.init(utf8: "abcd"), headers: [try field("Content-Length", "4")])
        )
    }

    @Test func `15.3.7.3 a response of another status combines nothing`() throws {
        #expect(Ranges.Combination([try response(0...0, .notModified, [])]) == nil)
    }
}
