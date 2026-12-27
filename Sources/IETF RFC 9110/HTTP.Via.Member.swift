import Byte
public import IETF_RFC_3986
import Product_Macro

extension IETF.RFC.`9110`.Via {

    @Memberwise
    @frozen public struct Member: Hashable {

        @Default(nil)
        public let protocolName: IETF.RFC.`9110`.Token?

        public let protocolVersion: IETF.RFC.`9110`.Token

        public let receivedBy: IETF.RFC.`9110`.Token

        @Default(nil)
        public let port: IETF.RFC.`3986`.URI.Port?

        public var comment: IETF.RFC.`9110`.Comment?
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

extension IETF.RFC.`9110`.Via.Member {

    var written: [Byte] {
        var head = protocolName.map { "\($0)/" } ?? ""
        head += "\(protocolVersion) \(receivedBy)"
        if let port { head += ":\(port)" }
        var written = [Byte](utf8: head)
        if let comment {
            written.append(Byte(bitPattern: 0x20))
            written += comment.written
        }
        return written
    }
}

extension IETF.RFC.`9110`.Via.Member: CustomStringConvertible {

    public var description: String {
        String(decoding: written, as: UTF8.self)
    }
}

extension IETF.RFC.`9110`.Via.Member: Swift.Sendable {}
