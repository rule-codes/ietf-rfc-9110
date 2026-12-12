#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_9110
    import Testing

    extension Allocations {
        @Test
        func `a challenge keeps its realm in a parameter dictionary`() {
            Self.record("IETF.RFC.`9110`.Authentication.Challenge.init(scheme:realm:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`9110`.Authentication.Challenge(scheme: .basic, realm: "a"))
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
        func `a media type with a charset keeps a new parameter dictionary`() {
            Self.record("IETF.RFC.`9110`.MediaType.with(charset:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`9110`.MediaType.plain.with(charset: "a"))
            }
        }

        @Test
        func `a UTF-8 media type keeps a new parameter dictionary`() {
            Self.record("IETF.RFC.`9110`.MediaType.utf8", expected: 1) {
                Benchmark.consume(IETF.RFC.`9110`.MediaType.plain.utf8)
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
    }
#endif
