#if Coder
    import IETF_RFC_5322
    import IETF_RFC_9110
    import Testing

    @Suite
    struct `HTTP.Precondition.Outcome Tests` {

        static let modified = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777)

        static let selected = HTTP.Precondition.Selected(
            entityTag: .strong("a"),
            modification: .init(moment: modified, now: .init(secondsSinceEpoch: 784_112_777), strength: .strong)
        )

        static let same = "Sun, 06 Nov 1994 08:49:37 GMT"

        static let earlier = "Sun, 06 Nov 1994 08:49:36 GMT"

        static func outcome(
            _ method: HTTP.Method,
            _ lines: [(String, String)],
            against selected: HTTP.Precondition.Selected? = Self.selected
        ) throws -> HTTP.Precondition.Outcome {
            let request = IETF.RFC.`9110`.Message.Request<Never>(
                method: method,
                target: .asterisk,
                headers: .init(try lines.map { try HTTP.Field(name: $0.0, value: $0.1) })
            )
            return HTTP.Precondition.evaluate(request, against: selected)
        }

        @Test(.tags(.`section 13.1.2`, .`section 13.2.2`, .`rule If-None-Match`))
        func `If-None-Match gives 304 to GET and HEAD and 412 to other methods`() throws {
            let lines = [("If-None-Match", "W/\"a\"")]
            #expect(try Self.outcome(.get, lines) == .notModified)
            #expect(try Self.outcome(.head, lines) == .notModified)
            #expect(try Self.outcome(.put, lines) == .failed)
            #expect(try Self.outcome(.put, [("If-None-Match", "*")], against: nil) == .proceed)
        }

        @Test
        func `every field line of a list counts`() throws {
            #expect(try Self.outcome(.get, [("If-None-Match", "\"b\""), ("If-None-Match", "\"a\"")]) == .notModified)
            #expect(try Self.outcome(.put, [("If-Match", "\"b\""), ("If-Match", "\"a\"")]) == .proceed)
        }

        @Test(.tags(.`section 13.1.1`, .`section 13.2.2`, .`rule If-Match`))
        func `If-Match comes first and refuses what is no list`() throws {
            #expect(try Self.outcome(.get, [("If-Match", "\"b\""), ("If-None-Match", "\"a\"")]) == .failed)
            #expect(try Self.outcome(.put, [("If-Match", "nonsense")]) == .failed)
            #expect(try Self.outcome(.put, [("If-Match", "")]) == .failed)
            #expect(try Self.outcome(.put, [("If-None-Match", "nonsense")]) == .proceed)
        }

        @Test(.tags(.`section 13.1.4`, .`section 13.2.2`, .`rule If-Unmodified-Since`))
        func `If-Unmodified-Since counts only without If-Match`() throws {
            #expect(try Self.outcome(.put, [("If-Unmodified-Since", Self.earlier)]) == .failed)
            #expect(try Self.outcome(.put, [("If-Unmodified-Since", Self.same)]) == .proceed)
            #expect(try Self.outcome(.put, [("If-Match", "\"a\""), ("If-Unmodified-Since", Self.earlier)]) == .proceed)
        }

        @Test(.tags(.`section 13.1.3`, .`section 13.2.2`, .`rule If-Modified-Since`))
        func `If-Modified-Since counts only for GET and HEAD without If-None-Match`() throws {
            let lines = [("If-Modified-Since", Self.same)]
            #expect(try Self.outcome(.get, lines) == .notModified)
            #expect(try Self.outcome(.head, lines) == .notModified)
            #expect(try Self.outcome(.post, lines) == .proceed)
            #expect(try Self.outcome(.get, lines + [("If-None-Match", "\"b\"")]) == .proceed)
        }

        @Test(.tags(.`section 13.1.3`, .`section 13.1.4`, .`rule If-Modified-Since`, .`rule If-Unmodified-Since`))
        func `an invalid date or a list of dates is ignored`() throws {
            #expect(try Self.outcome(.get, [("If-Modified-Since", "yesterday")]) == .proceed)
            #expect(try Self.outcome(.get, [("If-Modified-Since", Self.same), ("If-Modified-Since", Self.same)]) == .proceed)
            #expect(try Self.outcome(.put, [("If-Unmodified-Since", "\(Self.earlier), \(Self.earlier)")]) == .proceed)
        }

        @Test(.tags(.`section 13.2.1`), arguments: [HTTP.Method.connect, .options, .trace])
        func `preconditions are ignored for methods that select no representation`(_ method: HTTP.Method) throws {
            #expect(try Self.outcome(method, [("If-Match", "\"b\""), ("If-None-Match", "*")]) == .proceed)
        }

        @Test(.tags(.`section 13.1.5`, .`section 13.2.2`, .`rule If-Range`))
        func `If-Range ignores Range on a mismatch and counts only for GET with Range`() throws {
            let range = ("Range", "bytes=0-1")
            #expect(try Self.outcome(.get, [range, ("If-Range", "\"a\"")]) == .proceed)
            #expect(try Self.outcome(.get, [range, ("If-Range", "\"b\"")]) == .ignoringRange)
            #expect(try Self.outcome(.get, [range, ("If-Range", "W/\"a\"")]) == .ignoringRange)
            #expect(try Self.outcome(.get, [range, ("If-Range", Self.same)]) == .proceed)
            #expect(try Self.outcome(.get, [range, ("If-Range", Self.earlier)]) == .ignoringRange)
            #expect(try Self.outcome(.get, [range, ("If-Range", "nonsense")]) == .ignoringRange)
            #expect(try Self.outcome(.get, [("If-Range", "\"b\"")]) == .proceed)
            #expect(try Self.outcome(.head, [range, ("If-Range", "\"b\"")]) == .proceed)
        }
    }
#endif
