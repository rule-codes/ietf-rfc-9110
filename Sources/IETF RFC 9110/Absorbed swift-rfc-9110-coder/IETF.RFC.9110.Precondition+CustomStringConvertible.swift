#if Coder
    import Byte
    import Coder
    import Cursor
    import Parser
    public import IETF_RFC_5322
    import Standard_Library_Extensions

    extension IETF.RFC.`9110`.Precondition {

        public static func parseIfMatch(_ headerValue: String) -> IETF.RFC.`9110`.Precondition? {
            tags(in: [Byte](utf8: headerValue)).map(IETF.RFC.`9110`.Precondition.ifMatch)
        }

        public static func parseIfNoneMatch(_ headerValue: String) -> IETF.RFC.`9110`.Precondition? {
            tags(in: [Byte](utf8: headerValue)).map(IETF.RFC.`9110`.Precondition.ifNoneMatch)
        }

        public static func parseIfModifiedSince(
            _ headerValue: String,
            now: IETF.RFC.`5322`.DateTime
        ) -> IETF.RFC.`9110`.Precondition? {
            guard let dateTime = IETF.RFC.`9110`.Field.Value(unchecked: headerValue).dateTime(now: now) else { return nil }
            return .ifModifiedSince(dateTime)
        }

        public static func parseIfUnmodifiedSince(
            _ headerValue: String,
            now: IETF.RFC.`5322`.DateTime
        ) -> IETF.RFC.`9110`.Precondition? {
            guard let dateTime = IETF.RFC.`9110`.Field.Value(unchecked: headerValue).dateTime(now: now) else { return nil }
            return .ifUnmodifiedSince(dateTime)
        }

        public static func parseIfRange(_ headerValue: String, now: IETF.RFC.`5322`.DateTime) -> IETF.RFC.`9110`.Precondition? {
            ifRange(headerValue, reference: now)
        }

        static func ifRange(_ headerValue: String, reference: IETF.RFC.`5322`.DateTime?) -> IETF.RFC.`9110`.Precondition? {
            ifRange(octets: [Byte](utf8: String(headerValue.trimming(where: { $0.isWhitespace }))), reference: reference)
        }

        static func ifRange(octets: [Byte], reference: IETF.RFC.`5322`.DateTime?) -> IETF.RFC.`9110`.Precondition? {
            if let etag = IETF.RFC.`9110`.Representation.Validator.EntityTag.parse(octets: octets) {
                return .ifRange(.entityTag(etag))
            }

            let value = IETF.RFC.`9110`.Field.Value(unchecked: octets)
            guard let dateTime = value.dateTime(reference: reference) else { return nil }
            return .ifRange(.lastModified(dateTime))
        }

        static func tags(in octets: [Byte]) -> IETF.RFC.`9110`.Precondition.Tags? {
            if octets.lazy.map({ $0.bitPattern }).filter({ $0 != 0x20 && $0 != 0x09 }).elementsEqual([0x2A]) {
                return .any
            }

            var input = ArraySlice(octets)
            var listed: [IETF.RFC.`9110`.Representation.Validator.EntityTag] = []
            var isSeparated = true
            while true {
                IETF.RFC.`9110`.OWS.Coder<ArraySlice<Byte>, [Byte]>().parse(&input)
                guard let next = input.first else { break }
                if next.bitPattern == 0x2C {
                    input.removeFirst()
                    isSeparated = true
                    continue
                }
                guard isSeparated else { return nil }
                do throws(IETF.RFC.`9110`.Representation.Validator.EntityTag.Error) {
                    listed.append(try IETF.RFC.`9110`.Representation.Validator.EntityTag.coder.parse(&input))
                } catch {
                    return nil
                }
                isSeparated = false
            }
            return listed.isEmpty ? nil : .listed(listed)
        }
    }

    extension IETF.RFC.`9110`.Precondition {

        public var headerValue: String {
            switch self {
            case .ifMatch(let tags), .ifNoneMatch(let tags):
                switch tags {
                case .any:
                    return "*"

                case .listed(let etags):
                    return etags.map { $0.headerValue }.joined(separator: ", ")
                }

            case .ifModifiedSince(let date):
                return IETF.RFC.`9110`.Field.Value(dateTime: date).text

            case .ifUnmodifiedSince(let date):
                return IETF.RFC.`9110`.Field.Value(dateTime: date).text

            case .ifRange(.entityTag(let etag)):
                return etag.headerValue

            case .ifRange(.lastModified(let date)):
                return IETF.RFC.`9110`.Field.Value(dateTime: date).text
            }
        }
    }

    extension IETF.RFC.`9110`.Precondition: CustomStringConvertible {

        public var description: String {
            "\(headerName): \(headerValue)"
        }
    }
#endif
