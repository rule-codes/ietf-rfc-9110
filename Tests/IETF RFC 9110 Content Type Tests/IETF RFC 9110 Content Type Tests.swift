#if RFC2045
    import IETF_RFC_9110_Content_Type
    import IETF_RFC_2045
    import IETF_RFC_9110
    import Testing

    extension IETF.RFC.`9110`.MediaType {

        @Suite
        struct Test {
            @Suite
            struct Unit {
                @Test
                func `ContentType converges to MediaType`() throws {
                    let contentType = try IETF.RFC.`2045`.ContentType("text/html; charset=UTF-8")
                    let mediaType = IETF.RFC.`9110`.MediaType(contentType)
                    #expect(mediaType.type == "text")
                    #expect(mediaType.subtype == "html")
                    #expect(mediaType.parameters["charset"] == "UTF-8")
                }

                @Test
                func `MediaType converges to ContentType`() throws {
                    let mediaType = IETF.RFC.`9110`.MediaType("application", "json")
                    let contentType = try IETF.RFC.`2045`.ContentType(mediaType)
                    #expect(contentType.type == "application")
                    #expect(contentType.subtype == "json")
                    #expect(contentType.parameters.isEmpty)
                }

                @Test
                func `MediaType with parameter converges to ContentType`() throws {
                    let mediaType = IETF.RFC.`9110`.MediaType(
                        "multipart",
                        "form-data",
                        parameters: ["boundary": "abc123"]
                    )
                    let contentType = try IETF.RFC.`2045`.ContentType(mediaType)
                    #expect(
                        contentType.parameters[.boundary] == "abc123"
                    )
                }
            }

            @Suite
            struct `Edge Case` {
                @Test
                func `invalid MediaType type rejects`() {
                    let mediaType = IETF.RFC.`9110`.MediaType("", "plain")
                    #expect(throws: IETF.RFC.`2045`.ContentType.Error.self) {
                        try IETF.RFC.`2045`.ContentType(mediaType)
                    }
                }

                @Test
                func `quoted parameter value survives`() throws {
                    let mediaType = IETF.RFC.`9110`.MediaType(
                        "multipart",
                        "form-data",
                        parameters: ["boundary": "with space"]
                    )
                    let contentType = try IETF.RFC.`2045`.ContentType(mediaType)
                    #expect(
                        contentType.parameters[.boundary] == "with space"
                    )
                }
            }

            @Suite
            struct Integration {
                @Test
                func `round trip preserves identity`() throws {
                    let original = try IETF.RFC.`2045`.ContentType("multipart/form-data; boundary=xYz-123")
                    let roundTripped = try IETF.RFC.`2045`.ContentType(IETF.RFC.`9110`.MediaType(original))
                    #expect(roundTripped == original)
                }
            }
        }
    }
#endif
