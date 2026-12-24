import Byte
public import IETF_RFC_3986

extension IETF.RFC.`9110`.Via {

    @frozen public struct Member: Hashable {

        public let protocolName: IETF.RFC.`9110`.Token?

        public let protocolVersion: IETF.RFC.`9110`.Token

        public let receivedBy: IETF.RFC.`9110`.Token

        public let port: IETF.RFC.`3986`.URI.Port?

        public var comment: IETF.RFC.`9110`.Comment?

        public init(
            protocolName: IETF.RFC.`9110`.Token? = nil,
            protocolVersion: IETF.RFC.`9110`.Token,
            receivedBy: IETF.RFC.`9110`.Token,
            port: IETF.RFC.`3986`.URI.Port? = nil,
            comment: IETF.RFC.`9110`.Comment? = nil
        ) {
            self.protocolName = protocolName
            self.protocolVersion = protocolVersion
            self.receivedBy = receivedBy
            self.port = port
            self.comment = comment
        }
    }
}

extension IETF.RFC.`9110`.Via.Member {

    static func scan(_ scanner: inout IETF.RFC.`9110`.Field.Scanner) -> Self? {
        guard var version = scanner.token() else { return nil }
        var name: IETF.RFC.`9110`.Token?
        if scanner.consume(0x2F) {
            guard let next = scanner.token() else { return nil }
            (name, version) = (version, next)
        }
        guard scanner.skipWhitespace(), let receivedBy = scanner.token() else { return nil }
        var port: IETF.RFC.`3986`.URI.Port?
        if scanner.consume(0x3A) {
            let digits = scanner.digits()
            if !digits.isEmpty {
                do throws(IETF.RFC.`3986`.URI.Port.Error) {
                    port = try IETF.RFC.`3986`.URI.Port(ascii: digits.utf8.map { Byte(bitPattern: $0) })
                } catch {
                    return nil
                }
            }
        }
        var comment: IETF.RFC.`9110`.Comment?
        var probe = scanner
        if probe.skipWhitespace(), probe.peek() == 0x28 {
            guard let parsed = IETF.RFC.`9110`.Comment.scan(&probe) else { return nil }
            comment = parsed
            scanner = probe
        }
        return Self(protocolName: name, protocolVersion: version, receivedBy: receivedBy, port: port, comment: comment)
    }
}

extension IETF.RFC.`9110`.Via.Member: CustomStringConvertible {

    public var description: String {
        var result = protocolName.map { "\($0)/" } ?? ""
        result += "\(protocolVersion) \(receivedBy)"
        if let port { result += ":\(port)" }
        if let comment { result += " \(comment)" }
        return result
    }
}
