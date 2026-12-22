#if Coder
    import IETF_RFC_5322
    import IETF_RFC_9110
    import Testing

    @Suite
    struct `HTTP.Precondition.Coder Tests` {

        @Test(.timeLimit(.minutes(1)))
        func `Parse If-Modified-Since as an HTTP-date`() async throws {
            let precondition = HTTP.Precondition.parseIfModifiedSince("Sun, 06 Nov 1994 08:49:37 GMT")

            #expect(precondition == .ifModifiedSince(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777)))
        }

        @Test(.timeLimit(.minutes(1)))
        func `Parse If-Unmodified-Since as an HTTP-date`() async throws {
            let precondition = HTTP.Precondition.parseIfUnmodifiedSince("Sun, 06 Nov 1994 08:49:37 GMT")

            #expect(precondition == .ifUnmodifiedSince(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777)))
        }

        @Test(.timeLimit(.minutes(1)))
        func `Parse If-Range as an HTTP-date`() async throws {
            let precondition = HTTP.Precondition.parseIfRange("Sun, 06 Nov 1994 08:49:37 GMT")

            #expect(precondition == .ifRange(.lastModified(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777))))
        }

        @Test(.timeLimit(.minutes(1)))
        func `Parse If-Range as an entity tag`() async throws {
            let precondition = HTTP.Precondition.parseIfRange("\"xyzzy\"")

            #expect(precondition == .ifRange(.entityTag(.strong("xyzzy"))))
        }

        @Test(.timeLimit(.minutes(1)))
        func `Serialize a date precondition as an IMF-fixdate`() async throws {
            let precondition = HTTP.Precondition.ifModifiedSince(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777))

            #expect(precondition.headerValue == "Sun, 06 Nov 1994 08:49:37 GMT")
            #expect(precondition.description == "If-Modified-Since: Sun, 06 Nov 1994 08:49:37 GMT")
        }

        @Test(.timeLimit(.minutes(1)))
        func `Round trip a date precondition`() async throws {
            let original = HTTP.Precondition.ifUnmodifiedSince(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777))

            #expect(HTTP.Precondition.parseIfUnmodifiedSince(original.headerValue) == original)
        }

        @Test(.timeLimit(.minutes(1)))
        func `Parse an invalid date`() async throws {
            #expect(HTTP.Precondition.parseIfModifiedSince("not a date") == nil)
            #expect(HTTP.Precondition.parseIfUnmodifiedSince("") == nil)
        }
    }
    extension `HTTP.Precondition.Coder Tests` {
        @Test
        func `entity tag preconditions compare the listed tags with the current one`() {
            let current = HTTP.Representation.Validator.EntityTag.strong("a")
            let other = HTTP.Representation.Validator.EntityTag.strong("b")
            let listed = HTTP.Precondition.ifMatch([other, current])
            #expect(listed.evaluate(currentETag: current, lastModified: nil))
            #expect(!HTTP.Precondition.ifMatch([other]).evaluate(currentETag: current, lastModified: nil))
            #expect(HTTP.Precondition.ifMatch([HTTP.Precondition.wildcardTag]).evaluate(currentETag: current, lastModified: nil))
            #expect(!listed.evaluate(currentETag: nil, lastModified: nil))

            #expect(!HTTP.Precondition.ifNoneMatch([current]).evaluate(currentETag: current, lastModified: nil))
            #expect(HTTP.Precondition.ifNoneMatch([other]).evaluate(currentETag: current, lastModified: nil))
            #expect(!HTTP.Precondition.ifNoneMatch([HTTP.Precondition.wildcardTag]).evaluate(currentETag: current, lastModified: nil))
            #expect(HTTP.Precondition.ifNoneMatch([other]).evaluate(currentETag: nil, lastModified: nil))

            #expect(HTTP.Precondition.ifRange(.entityTag(current)).evaluate(currentETag: current, lastModified: nil))
            #expect(!HTTP.Precondition.ifRange(.entityTag(current)).evaluate(currentETag: nil, lastModified: nil))
        }

        @Test
        func `date preconditions compare the date with the last change`() throws {
            let date = try #require(HTTP.Precondition.parseIfModifiedSince("Sun, 06 Nov 1994 08:49:37 GMT"))
            guard case .ifModifiedSince(let moment) = date else {
                Issue.record("not an If-Modified-Since")
                return
            }
            #expect(!date.evaluate(currentETag: nil, lastModified: moment))
            #expect(date.evaluate(currentETag: nil, lastModified: nil))
            #expect(HTTP.Precondition.ifUnmodifiedSince(moment).evaluate(currentETag: nil, lastModified: moment))
            #expect(HTTP.Precondition.ifUnmodifiedSince(moment).evaluate(currentETag: nil, lastModified: nil))
            #expect(HTTP.Precondition.ifRange(.lastModified(moment)).evaluate(currentETag: nil, lastModified: moment))
            #expect(!HTTP.Precondition.ifRange(.lastModified(moment)).evaluate(currentETag: nil, lastModified: nil))
        }

        @Test
        func `each precondition is written as its header line`() throws {
            let text = "Sun, 06 Nov 1994 08:49:37 GMT"
            let lines = [
                HTTP.Precondition.parseIfMatch("\"a\", \"b\""),
                HTTP.Precondition.parseIfMatch(" * "),
                HTTP.Precondition.parseIfNoneMatch("*"),
                HTTP.Precondition.parseIfNoneMatch("W/\"a\""),
                HTTP.Precondition.parseIfModifiedSince(text),
                HTTP.Precondition.parseIfUnmodifiedSince(text),
                HTTP.Precondition.parseIfRange("\"a\""),
                HTTP.Precondition.parseIfRange(text),
            ].map { $0?.description }
            #expect(
                lines == [
                    "If-Match: \"a\", \"b\"",
                    "If-Match: *",
                    "If-None-Match: *",
                    "If-None-Match: W/\"a\"",
                    "If-Modified-Since: \(text)",
                    "If-Unmodified-Since: \(text)",
                    "If-Range: \"a\"",
                    "If-Range: \(text)",
                ]
            )
            #expect(HTTP.Precondition.parseIfMatch("") == nil)
            #expect(HTTP.Precondition.parseIfRange("nonsense") == nil)
        }

        @Test
        func `a validator is written as its tag or its date`() throws {
            #expect(HTTP.Representation.Validator.entityTag(.strong("a")).description == "\"a\"")
            let text = "Sun, 06 Nov 1994 08:49:37 GMT"
            let condition = try #require(HTTP.Precondition.parseIfRange(text))
            guard case .ifRange(let validator) = condition else {
                Issue.record("not an If-Range")
                return
            }
            #expect(validator.description == text)
            #expect(HTTP.Representation.Validator.EntityTag.parse("\"a\"") == .strong("a"))
            #expect(HTTP.Representation.Validator.EntityTag.parse("a") == nil)
        }
    }
#endif
