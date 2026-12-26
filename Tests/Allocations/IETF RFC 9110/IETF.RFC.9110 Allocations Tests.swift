#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_9110
    import Testing

    extension Allocations {
        @Test
        func `a challenge keeps its realm in one parameter array`() {
            Self.record("IETF.RFC.`9110`.Authentication.Challenge.init(scheme:realm:)", expected: 1) {
                do throws(IETF.RFC.`9110`.Authentication.Parameters.Error) {
                    Benchmark.consume(try IETF.RFC.`9110`.Authentication.Challenge(scheme: .basic, realm: "a"))
                } catch {
                }
            }
        }

        @Test
        func `basic credentials keep their encoded token`() {
            Self.record("IETF.RFC.`9110`.Authentication.Credentials.basic(username:password:)", expected: 1) {
                do throws(IETF.RFC.`9110`.Authentication.Credentials.Error) {
                    Benchmark.consume(try IETF.RFC.`9110`.Authentication.Credentials.basic(username: "a", password: "a"))
                } catch {
                }
            }
        }

        @Test
        func `a vary keeps its lowercased field names in one array`() {
            Self.record("IETF.RFC.`9110`.Negotiation.Vary.init(fieldNames:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`9110`.Negotiation.Vary(fieldNames: ["a"]))
            }
        }

        @Test
        func `a vary literal keeps its lowercased field names in one array`() {
            Self.record("IETF.RFC.`9110`.Negotiation.Vary.init(arrayLiteral:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`9110`.Negotiation.Vary(arrayLiteral: "a"))
            }
        }

        @Test
        func `a target that is not a path keeps an RFC 3986 URI`() {
            Self.record("IETF.RFC.`9110`.Target.init(unchecked:)", expected: 5) {
                Benchmark.consume(IETF.RFC.`9110`.Target(unchecked: "a"))
            }
        }

        @Test
        func `a standard reason phrase is built once and shared`() {
            Self.record("IETF.RFC.`9110`.Status.Reason.init(_: IETF.RFC.`9110`.Status)", expected: 0) {
                Benchmark.consume(IETF.RFC.`9110`.Status.Reason(IETF.RFC.`9110`.Status.ok))
            }
        }

        @Test
        func `the best encoding keeps the preferred qualities in one dictionary`() {
            Self.record("IETF.RFC.`9110`.Negotiation.EncodingPreference.best(of:accepting:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`9110`.Negotiation.EncodingPreference.best(of: [.gzip], accepting: [.init(encoding: .gzip)]))
            }
        }

        @Test
        func `a plain ASCII field value keeps the text it is given`() {
            let text = String(repeating: "a", count: 64)
            Self.record("IETF.RFC.`9110`.Field.Value.init(_: String)", expected: 0) {
                do throws(IETF.RFC.`9110`.Field.Error) {
                    Benchmark.consume(try IETF.RFC.`9110`.Field.Value(text))
                } catch {
                }
            }
        }

        @Test
        func `a plain ASCII field value reads its octets into one text`() {
            let bytes = [Byte](utf8: String(repeating: "a", count: 64))
            Self.record("IETF.RFC.`9110`.Field.Value.init(_: [Byte])", expected: 1) {
                do throws(IETF.RFC.`9110`.Field.Error) {
                    Benchmark.consume(try IETF.RFC.`9110`.Field.Value(bytes))
                } catch {
                }
            }
        }

        @Test
        func `a plain ASCII field value received reads its octets into one text`() {
            let bytes = [Byte](utf8: String(repeating: "a", count: 64))
            Self.record("IETF.RFC.`9110`.Field.Value.init(received:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`9110`.Field.Value(received: bytes))
            }
        }

        @Test
        func `a field value made from an array of octets keeps them in one text`() {
            let bytes = [Byte](utf8: String(repeating: "a", count: 512))
            Self.record("IETF.RFC.`9110`.Field.Value.init(unchecked: some Swift.Collection<Byte>)", expected: 1) {
                Benchmark.consume(IETF.RFC.`9110`.Field.Value(unchecked: bytes))
            }
        }

        @Test
        func `a field value made from a slice of octets copies them once`() {
            let bytes = [Byte](utf8: String(repeating: "a", count: 512))[1...]
            Self.record("IETF.RFC.`9110`.Field.Value.init(unchecked: some Swift.Collection<Byte>)", expected: 2) {
                Benchmark.consume(IETF.RFC.`9110`.Field.Value(unchecked: bytes))
            }
        }

        @Test
        func `a field value made from octets mapped from bit patterns copies them once`() {
            let patterns = [UInt8](repeating: 0x61, count: 512)
            Self.record("IETF.RFC.`9110`.Field.Value.init(unchecked: some Swift.Collection<Byte>)", expected: 2) {
                Benchmark.consume(IETF.RFC.`9110`.Field.Value(unchecked: patterns.lazy.map(Byte.init(bitPattern:))))
            }
        }

        @Test
        func `a field value is written into the buffer that waits for it`() {
            let value = IETF.RFC.`9110`.Field.Value(unchecked: String(repeating: "a", count: 64))
            var buffer: [Byte] = []
            buffer.reserveCapacity(1 << 20)
            Self.record("IETF.RFC.`9110`.Field.Value.serialize(into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                value.serialize(into: &buffer)
            }
        }
    }
#endif
