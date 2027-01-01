import IETF_RFC_9110
import Testing

extension HTTP.Message.Headers {
    @Suite
    struct Merge {
        private func field(_ name: String, _ value: String) throws -> HTTP.Field {
            try HTTP.Field(name: name, value: value)
        }

        @Test(.tags(.`section 5.3`))
        func `Section 5.2: field lines of one name keep their order, first side before later`() throws {
            let first: HTTP.Message.Headers = [try field("Accept", "a"), try field("Accept", "b")]
            let later: HTTP.Message.Headers = [try field("Accept", "c")]
            let merged = first.merging(later, onlyOnce: [], keeping: .first)

            #expect(merged.values(.accept).map(\.description) == ["a", "b", "c"])
        }

        @Test
        func `Section 5.1: field names are compared without regard to case`() throws {
            let first: HTTP.Message.Headers = [try field("accept", "a")]
            let later: HTTP.Message.Headers = [try field("ACCEPT", "b")]
            let merged = first.merging(later, onlyOnce: [], keeping: .first)

            #expect(merged.values(.accept).map(\.description) == ["a", "b"])
        }

        @Test
        func `Section 5.2: lines of different names are all kept`() throws {
            let first: HTTP.Message.Headers = [try field("Accept", "a")]
            let later: HTTP.Message.Headers = [try field("Vary", "v")]
            let merged = first.merging(later, onlyOnce: [], keeping: .first)

            #expect(merged.count == 2)
            #expect(merged.values(.vary).map(\.description) == ["v"])
        }

        @Test(.tags(.`section 5.3`))
        func `Section 5.3: a field that may occur once keeps the named side`() throws {
            let first: HTTP.Message.Headers = [try field("Content-Type", "text/plain")]
            let later: HTTP.Message.Headers = [try field("content-type", "text/html")]

            let keepFirst = first.merging(later, onlyOnce: [.contentType], keeping: .first)
            #expect(keepFirst.values(.contentType).map(\.description) == ["text/plain"])

            let keepLater = first.merging(later, onlyOnce: [.contentType], keeping: .later)
            #expect(keepLater.values(.contentType).map(\.description) == ["text/html"])
        }

        @Test
        func `Section 5.3: a field that may occur once and only one side holds stays`() throws {
            let first: HTTP.Message.Headers = [try field("Content-Type", "text/plain")]
            let later: HTTP.Message.Headers = [try field("Accept", "a")]
            let merged = first.merging(later, onlyOnce: [.contentType], keeping: .later)

            #expect(merged.values(.contentType).map(\.description) == ["text/plain"])
            #expect(merged.count == 2)
        }

        @Test
        func `Section 5.2: merging with an empty section changes nothing`() throws {
            let headers: HTTP.Message.Headers = [try field("Accept", "a"), try field("Vary", "v")]

            #expect(headers.merging([], onlyOnce: [], keeping: .first) == headers)
            #expect(HTTP.Message.Headers([]).merging(headers, onlyOnce: [], keeping: .first) == headers)
        }
    }
}
