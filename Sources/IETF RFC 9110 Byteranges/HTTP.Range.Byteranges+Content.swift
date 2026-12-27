#if Byteranges
    public import Byte
    public import IETF_RFC_2046
    public import IETF_RFC_9110

    extension IETF.RFC.`9110`.Range.Byteranges {

        public func content(boundary: IETF.RFC.`2046`.Boundary) throws(Error) -> [Byte] {
            let delimiter = [Byte](utf8: "--\(boundary.description)")
            var writer = IETF.RFC.`2046`.Multipart.Writer(boundary: boundary)
            var buffer: [Byte] = []
            guard !parts.contains(where: { Self.contains($0.content, delimiter) }) else { throw .boundaryInContent }
            do throws(IETF.RFC.`2046`.Multipart.Writer.Error) {
                for part in parts {
                    var fields: [IETF.RFC.`2046`.Entity.Field] = []
                    if let contentType = part.contentType {
                        fields.append(.init(name: IETF.RFC.`9110`.Field.Name.contentType.description, value: contentType.bytes))
                    }
                    fields.append(.init(name: IETF.RFC.`9110`.Field.Name.contentRange.description, value: part.contentRange.bytes))
                    try writer.write(.fields(fields), into: &buffer)
                    try writer.write(.content(ArraySlice(part.content)), into: &buffer)
                    try writer.write(.partEnd, into: &buffer)
                }
                try writer.write(.end, into: &buffer)
            } catch {
                throw .write(error)
            }
            return buffer
        }

        public init(
            reading content: [Byte],
            boundary: IETF.RFC.`2046`.Boundary,
            limits: IETF.RFC.`2046`.Multipart.Limits = .init()
        ) throws(Error) {
            var reader = IETF.RFC.`2046`.Multipart.Reader(boundary: boundary, limits: limits)
            reader.append(content)
            reader.finish()
            var parts: [Part] = []
            var fields: [IETF.RFC.`2046`.Entity.Field] = []
            var body: [Byte] = []
            reading: while true {
                let event: IETF.RFC.`2046`.Multipart.Event?
                do throws(IETF.RFC.`2046`.Multipart.Reader.Error) {
                    event = try reader.next()
                } catch {
                    throw .read(error)
                }
                switch event {
                case .fields(let header): fields = header
                case .content(let bytes): body.append(contentsOf: bytes)

                case .partEnd:
                    guard let contentRange = Self.value(of: .contentRange, in: fields) else {
                        throw .missingContentRange
                    }
                    parts.append(
                        Part(
                            contentType: Self.value(of: .contentType, in: fields),
                            contentRange: contentRange,
                            content: body
                        )
                    )
                    body = []

                case .end, .none: break reading
                }
            }
            guard let byteranges = Self(parts: parts) else { throw .noPart }
            self = byteranges
        }

        private static func value(
            of name: IETF.RFC.`9110`.Field.Name,
            in fields: [IETF.RFC.`2046`.Entity.Field]
        ) -> IETF.RFC.`9110`.Field.Value? {
            fields.first { IETF.RFC.`9110`.Field.Name(unchecked: $0.name) == name }
                .map { .init(received: $0.value) }
        }

        private static func contains(_ content: [Byte], _ delimiter: [Byte]) -> Bool {
            let hyphen = Byte(bitPattern: 0x2D)
            var rest = content.drop { $0 != hyphen }
            while rest.count >= delimiter.count {
                if rest.starts(with: delimiter) { return true }
                rest = rest.dropFirst().drop { $0 != hyphen }
            }
            return false
        }
    }
#endif
