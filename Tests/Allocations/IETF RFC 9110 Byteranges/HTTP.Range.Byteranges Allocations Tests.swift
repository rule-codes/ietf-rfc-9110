#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_2046
    import IETF_RFC_9110
    import IETF_RFC_9110_Byteranges
    import Testing

    extension Allocations {
        @Test
        func `one part of 64 octets written with its boundary`() throws {
            let boundary = try IETF.RFC.`2046`.Boundary("THIS_STRING_SEPARATES")
            let part = IETF.RFC.`9110`.Range.Byteranges.Part(
                contentType: nil,
                contentRange: .init(unchecked: "bytes 0-63/64"),
                content: [Byte](repeating: Byte(bitPattern: 0x61), count: 64)
            )
            let parts = try #require(IETF.RFC.`9110`.Range.Byteranges(parts: [part]))
            Self.record("IETF.RFC.`9110`.Range.Byteranges.content(boundary:)", expected: 10) {
                do {
                    Benchmark.consume(try parts.content(boundary: boundary))
                } catch {
                }
            }
        }
    }
#endif
