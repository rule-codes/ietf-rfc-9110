import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Upgrade Tests` {
    @Test(.tags(.`section 7.8`, .`rule Upgrade`, .`rule protocol`, .`rule protocol-name`, .`rule protocol-version`))
    func `the example of section 7.8 is read and written`() throws {
        let text = "websocket, IRC/6.9, RTA/x11"
        let upgrade = try #require(HTTP.Upgrade(HTTP.Field.Value(unchecked: text)))
        #expect(upgrade.protocols.map(\.name.rawValue) == ["websocket", "IRC", "RTA"])
        #expect(HTTP.Field.Value(upgrade: upgrade).text == text)
    }

    @Test(.tags(.`section 7.8`, .`rule Upgrade`, .`rule protocol`, .`rule protocol-name`, .`rule protocol-version`))
    func `protocol names are compared without case`() throws {
        let upper = try #require(HTTP.Upgrade(HTTP.Field.Value(unchecked: "WebSocket")))
        let lower = try #require(HTTP.Upgrade(HTTP.Field.Value(unchecked: "websocket")))
        #expect(upper == lower)
        #expect(Set(upper.protocols + lower.protocols).count == 1)
    }
}

extension `HTTP.Upgrade Tests` {
    @Test(.tags(.`section 7.8`, .`rule Upgrade`, .`rule protocol`, .`rule protocol-name`, .`rule protocol-version`), arguments: ["@", "IRC/", "IRC/@"])
    func `a protocol outside the grammar is refused`(_ text: String) {
        #expect(HTTP.Upgrade(HTTP.Field.Value(unchecked: text)) == nil)
    }
}
