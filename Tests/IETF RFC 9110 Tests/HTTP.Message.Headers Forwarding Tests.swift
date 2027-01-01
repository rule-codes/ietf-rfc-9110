import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Message.Headers Forwarding Tests` {
    @Test(.tags(.`section 7.6`, .`section 7.6.1`, .`rule Connection`, .`rule connection-option`))
    func `Connection, what it names and the hop fields are not forwarded`() throws {
        let headers: HTTP.Message.Headers = [
            try .init(name: "Connection", value: "upgrade, X-Hop"),
            try .init(name: "x-hop", value: "1"),
            try .init(name: "Upgrade", value: "websocket"),
            try .init(name: "Keep-Alive", value: "timeout=5"),
            try .init(name: "Proxy-Connection", value: "close"),
            try .init(name: "TE", value: "trailers"),
            try .init(name: "Transfer-Encoding", value: "chunked"),
            try .init(name: "Cache-Control", value: "no-cache"),
        ]
        #expect(headers.forwarded().map(\.name) == [.cacheControl])
        let trailers: HTTP.Message.Trailers = [
            try .init(name: "X-Hop", value: "2"),
            try .init(name: "ETag", value: "\"a\""),
        ]
        #expect(trailers.forwarded(with: headers).map(\.name) == [.etag])
    }
}

extension `HTTP.Message.Headers Forwarding Tests` {
    @Test(.tags(.`section 7.6`, .`section 7.6.1`, .`rule Connection`, .`rule connection-option`))
    func `an empty member of Connection names nothing`() throws {
        let kept = try HTTP.Field(name: "B", value: "2")
        let headers: HTTP.Message.Headers = [
            .init(name: .connection, value: .init(unchecked: "a , ,")), try HTTP.Field(name: "A", value: "1"), kept,
        ]
        #expect(headers.forwarded() == [kept])
    }
}
