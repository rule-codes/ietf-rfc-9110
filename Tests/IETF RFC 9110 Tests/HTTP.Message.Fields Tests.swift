import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Message.Fields Tests` {
    @Test(.tags(.`section 6.5`, .`section 6.5.2`))
    func `header and trailer fields are read in order by index`() throws {
        let fields = [try HTTP.Field(name: "A", value: "1"), try HTTP.Field(name: "B", value: "2")]
        let headers = HTTP.Message.Headers(fields)
        let trailers = HTTP.Message.Trailers(fields)
        #expect(headers.indices.map { headers[$0] } == fields)
        #expect(trailers.indices.map { trailers[$0] } == fields)
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test
        func `an index at the end of the header fields stops the program`() async {
            await #expect(processExitsWith: .failure) {
                let headers: HTTP.Message.Headers = [HTTP.Field(name: .age, value: .init(unchecked: "1"))]
                _ = headers[headers.endIndex]
            }
        }

        @Test
        func `an index at the end of the trailer fields stops the program`() async {
            await #expect(processExitsWith: .failure) {
                let trailers: HTTP.Message.Trailers = [HTTP.Field(name: .age, value: .init(unchecked: "1"))]
                _ = trailers[trailers.endIndex]
            }
        }
    #endif
}
