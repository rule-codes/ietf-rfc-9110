#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_9110
    import Testing

    extension Allocations {
        @Test
        func `the answer to a request for two ranges`() throws {
            let range = try #require(IETF.RFC.`9110`.Range(.init(unchecked: "bytes=0-499,1000-1499")))
            Self.record("IETF.RFC.`9110`.Range.answer(method:length:policy:)", expected: 5) {
                Benchmark.consume(range.answer(method: .get, length: 10_000, policy: .init()))
            }
        }

        @Test
        func `a list of two tokens written into a buffer that waits for it`() {
            let list = IETF.RFC.`9110`.Field.Value.List(IETF.RFC.`9110`.Token.coder)
            let tokens = ["a", "b"].map(IETF.RFC.`9110`.Token.init(unchecked:))
            var buffer: [Byte] = []
            buffer.reserveCapacity(1 << 10)
            Self.record("IETF.RFC.`9110`.Field.Value.List.serialize(_:into:)", expected: 2) {
                buffer.removeAll(keepingCapacity: true)
                do {
                    try list.serialize(tokens, into: &buffer)
                } catch {
                }
            }
        }

        @Test
        func `a weighted token written into a buffer that waits for it`() throws {
            let weighted = IETF.RFC.`9110`.Negotiation.Weighted(IETF.RFC.`9110`.Token.coder)
            let token = IETF.RFC.`9110`.Token(unchecked: "gzip")
            let half = try #require(IETF.RFC.`9110`.Negotiation.QualityValue(500))
            var buffer: [Byte] = []
            buffer.reserveCapacity(1 << 10)
            Self.record("IETF.RFC.`9110`.Negotiation.Weighted.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                do {
                    try weighted.serialize((value: token, quality: half), into: &buffer)
                } catch {
                }
            }
        }
    }
#endif
