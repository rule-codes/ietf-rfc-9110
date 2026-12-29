import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Negotiation.MediaTypePreference Tests` {
    static let ranges = [
        "*/*", "text/*", "text/html", "text/plain", "application/json", "application/*", "text/html;level=1",
        "text/html;level=2;charset=UTF-8", "text/*;charset=utf-8", "*/*;level=1",
    ]

    static let types = [
        "text/html", "text/plain", "text/css", "application/json", "image/png", "text/html;level=1",
        "text/html;charset=utf-8;level=2", "text/plain;charset=UTF-8",
    ]

    @Test(arguments: 0..<1000)
    func `the one choice from a long list leads the ordered choices`(_ seed: Int) throws {
        var state = UInt64(seed)
        func next(_ bound: Int) -> Int {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((state >> 33) % UInt64(bound))
        }
        let preferences = try (0..<(9 + next(4))).map { _ in
            HTTP.Negotiation.MediaTypePreference(
                range: try #require(HTTP.MediaRange.parse(Self.ranges[next(Self.ranges.count)])),
                quality: HTTP.Negotiation.QualityValue([0, 500, 1000][next(3)]) ?? .default
            )
        }
        let offered = try (0..<(9 + next(4))).map { _ in try HTTP.MediaType(Self.types[next(Self.types.count)]) }

        #expect(
            HTTP.Negotiation.selectMediaType(from: offered, preferences: preferences)
                == HTTP.Negotiation.selectMediaTypes(from: offered, preferences: preferences).first,
            "\(offered) \(preferences)"
        )
    }
}
