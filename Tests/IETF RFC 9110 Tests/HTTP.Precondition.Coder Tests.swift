#if Coder
    import IETF_RFC_5322
    import IETF_RFC_9110
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite
    struct `HTTP.Precondition.Coder Tests` {

        static let now = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_798_000_000)

        @Test(.tags(.`section 13.1.3`, .`rule If-Modified-Since`), .hang)
        func `Parse If-Modified-Since as an HTTP-date`() async throws {
            let precondition = HTTP.Precondition.parseIfModifiedSince("Sun, 06 Nov 1994 08:49:37 GMT", now: Self.now)

            #expect(precondition == .ifModifiedSince(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777)))
        }

        @Test(.tags(.`section 13.1.4`, .`rule If-Unmodified-Since`), .hang)
        func `Parse If-Unmodified-Since as an HTTP-date`() async throws {
            let precondition = HTTP.Precondition.parseIfUnmodifiedSince("Sun, 06 Nov 1994 08:49:37 GMT", now: Self.now)

            #expect(precondition == .ifUnmodifiedSince(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777)))
        }

        @Test(.tags(.`section 13.1.5`, .`rule If-Range`), .hang)
        func `Parse If-Range as an HTTP-date`() async throws {
            let precondition = HTTP.Precondition.parseIfRange("Sun, 06 Nov 1994 08:49:37 GMT", now: Self.now)

            #expect(precondition == .ifRange(.lastModified(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777))))
        }

        @Test(.tags(.`section 13.1.5`, .`rule If-Range`), .hang)
        func `Parse If-Range as an entity tag`() async throws {
            let precondition = HTTP.Precondition.parseIfRange("\"xyzzy\"", now: Self.now)

            #expect(precondition == .ifRange(.entityTag(.strong("xyzzy"))))
        }

        @Test(.hang)
        func `Serialize a date precondition as an IMF-fixdate`() async throws {
            let precondition = HTTP.Precondition.ifModifiedSince(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777))

            #expect(precondition.headerValue == "Sun, 06 Nov 1994 08:49:37 GMT")
            #expect(precondition.description == "If-Modified-Since: Sun, 06 Nov 1994 08:49:37 GMT")
        }

        @Test(.hang)
        func `Round trip a date precondition`() async throws {
            let original = HTTP.Precondition.ifUnmodifiedSince(IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777))

            #expect(HTTP.Precondition.parseIfUnmodifiedSince(original.headerValue, now: Self.now) == original)
        }

        @Test(.hang)
        func `Parse an invalid date`() async throws {
            #expect(HTTP.Precondition.parseIfModifiedSince("not a date", now: Self.now) == nil)
            #expect(HTTP.Precondition.parseIfUnmodifiedSince("", now: Self.now) == nil)
        }
    }
    extension `HTTP.Precondition.Coder Tests` {
        @Test(.tags(.`section 8.8.1`, .`section 13`, .`section 13.1`, .`section 13.1.1`, .`section 13.1.2`, .`rule If-Match`, .`rule If-None-Match`))
        func `entity tag preconditions compare the listed tags with the current one`() {
            let current = HTTP.Representation.Validator.EntityTag.strong("a")
            let other = HTTP.Representation.Validator.EntityTag.strong("b")
            let selected = HTTP.Precondition.Selected(entityTag: current)
            let listed = HTTP.Precondition.ifMatch(.listed([other, current]))
            #expect(listed.evaluate(against: selected))
            #expect(!HTTP.Precondition.ifMatch(.listed([other])).evaluate(against: selected))
            #expect(!listed.evaluate(against: nil))

            #expect(!HTTP.Precondition.ifNoneMatch(.listed([current])).evaluate(against: selected))
            #expect(HTTP.Precondition.ifNoneMatch(.listed([other])).evaluate(against: selected))
            #expect(HTTP.Precondition.ifNoneMatch(.listed([other])).evaluate(against: nil))

            #expect(HTTP.Precondition.ifRange(.entityTag(current)).evaluate(against: selected))
            #expect(!HTTP.Precondition.ifRange(.entityTag(current)).evaluate(against: nil))
        }

        @Test(.tags(.`section 13.1.1`, .`section 13.1.2`, .`rule If-Match`, .`rule If-None-Match`))
        func `a wildcard asks whether a current representation exists`() {
            let untagged = HTTP.Precondition.Selected()
            #expect(HTTP.Precondition.ifMatch(.any).evaluate(against: untagged))
            #expect(!HTTP.Precondition.ifMatch(.any).evaluate(against: nil))
            #expect(!HTTP.Precondition.ifNoneMatch(.any).evaluate(against: untagged))
            #expect(HTTP.Precondition.ifNoneMatch(.any).evaluate(against: nil))
        }

        @Test
        func `a quoted asterisk is an entity tag and no wildcard`() {
            #expect(HTTP.Precondition.parseIfMatch("\"*\"") == .ifMatch(.listed([.strong("*")])))
            #expect(HTTP.Precondition.parseIfMatch("\"*\"")?.headerValue == "\"*\"")
            #expect(HTTP.Precondition.parseIfMatch("*") == .ifMatch(.any))
            #expect(HTTP.Precondition.parseIfMatch("*, \"a\"") == nil)
            #expect(!HTTP.Precondition.ifMatch(.listed([.strong("*")])).evaluate(against: HTTP.Precondition.Selected(entityTag: .strong("a"))))
        }

        @Test(.tags(.`section 13.1.1`, .`section 13.1.2`, .`rule If-Match`, .`rule If-None-Match`))
        func `the list examples of RFC 9110 are read`() {
            #expect(
                HTTP.Precondition.parseIfMatch("\"xyzzy\", \"r2d2xxxx\", \"c3piozzzz\"")
                    == .ifMatch(.listed([.strong("xyzzy"), .strong("r2d2xxxx"), .strong("c3piozzzz")]))
            )
            #expect(
                HTTP.Precondition.parseIfNoneMatch("W/\"xyzzy\", W/\"r2d2xxxx\", W/\"c3piozzzz\"")
                    == .ifNoneMatch(.listed([.weak("xyzzy"), .weak("r2d2xxxx"), .weak("c3piozzzz")]))
            )
            #expect(HTTP.Precondition.parseIfMatch("\"a,b\" , \"c\"") == .ifMatch(.listed([.strong("a,b"), .strong("c")])))
            #expect(HTTP.Precondition.parseIfMatch("\"a\" \"b\"") == nil)
            #expect(HTTP.Precondition.parseIfMatch("\"a\", junk") == nil)
        }

        @Test(.tags(.`section 13`, .`section 13.1`, .`section 13.1.3`, .`section 13.1.4`, .`rule If-Modified-Since`, .`rule If-Unmodified-Since`))
        func `date preconditions compare the date with the last change`() throws {
            let text = "Sat, 29 Oct 1994 19:43:31 GMT"
            let condition = try #require(HTTP.Precondition.parseIfModifiedSince(text, now: Self.now))
            guard case .ifModifiedSince(let moment) = condition else {
                Issue.record("not an If-Modified-Since")
                return
            }
            let unchanged = HTTP.Precondition.Selected(modification: .init(moment: moment, now: Self.now))
            #expect(!condition.evaluate(against: unchanged))
            #expect(condition.evaluate(against: HTTP.Precondition.Selected()))
            #expect(HTTP.Precondition.ifUnmodifiedSince(moment).evaluate(against: unchanged))
            #expect(HTTP.Precondition.ifUnmodifiedSince(moment).evaluate(against: HTTP.Precondition.Selected()))
        }

        @Test(.tags(.`section 8.8.2.2`, .`section 13.1.5`, .`rule If-Range`))
        func `an If-Range date must equal a strong Last-Modified exactly`() {
            let moment = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777)
            func selected(_ strength: HTTP.Representation.Validator.Strength) -> HTTP.Precondition.Selected {
                .init(modification: .init(moment: moment, now: Self.now, strength: strength))
            }
            #expect(HTTP.Precondition.ifRange(.lastModified(moment)).evaluate(against: selected(.strong)))
            #expect(!HTTP.Precondition.ifRange(.lastModified(moment)).evaluate(against: selected(.weak)))
            #expect(!HTTP.Precondition.ifRange(.lastModified(.init(secondsSinceEpoch: 784_111_778))).evaluate(against: selected(.strong)))
            #expect(!HTTP.Precondition.ifRange(.lastModified(moment)).evaluate(against: HTTP.Precondition.Selected()))
        }

        @Test(.tags(.`section 8.8.2.2`))
        func `a Last-Modified date is strong one second or more before the Date`() {
            let modified = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777)
            #expect(HTTP.Representation.Validator.Strength(lastModified: modified, date: modified) == .weak)
            #expect(HTTP.Representation.Validator.Strength(lastModified: modified, date: .init(secondsSinceEpoch: 784_111_778)) == .strong)
        }

        @Test(.tags(.`section 13`, .`section 13.1`))
        func `each precondition is written as its header line`() throws {
            let text = "Sun, 06 Nov 1994 08:49:37 GMT"
            let lines = [
                HTTP.Precondition.parseIfMatch("\"a\", \"b\""),
                HTTP.Precondition.parseIfMatch(" * "),
                HTTP.Precondition.parseIfNoneMatch("*"),
                HTTP.Precondition.parseIfNoneMatch("W/\"a\""),
                HTTP.Precondition.parseIfModifiedSince(text, now: Self.now),
                HTTP.Precondition.parseIfUnmodifiedSince(text, now: Self.now),
                HTTP.Precondition.parseIfRange("\"a\"", now: Self.now),
                HTTP.Precondition.parseIfRange(text, now: Self.now),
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
            #expect(HTTP.Precondition.parseIfRange("nonsense", now: Self.now) == nil)
        }

        @Test(.tags(.`section 8.8`))
        func `a validator is written as its tag or its date`() throws {
            #expect(HTTP.Representation.Validator.entityTag(.strong("a")).description == "\"a\"")
            let text = "Sun, 06 Nov 1994 08:49:37 GMT"
            let condition = try #require(HTTP.Precondition.parseIfRange(text, now: Self.now))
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
