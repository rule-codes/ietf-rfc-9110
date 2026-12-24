import Byte
import Cardinal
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

    @Test func `15.3.7.3 ranges that cover the representation become the whole`() throws {
        let transfers = [try transfer(6...9, "6789"), try transfer(0...3, "0123"), try transfer(2...7, "234567")]
        #expect(Ranges.Combination(transfers) == .complete(.init(utf8: "0123456789")))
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
