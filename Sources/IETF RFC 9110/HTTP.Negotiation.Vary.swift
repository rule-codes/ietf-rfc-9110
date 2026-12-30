extension IETF.RFC.`9110`.Negotiation {

    @frozen public struct Vary: Equatable, Hashable {

        public let fieldNames: [String]

        public let variesOnAllAspects: Bool

        public init(fieldNames: [String]) {
            let variesOnAllAspects = fieldNames.contains("*")
            self.fieldNames = variesOnAllAspects ? [] : fieldNames.map { $0.lowercased() }
            self.variesOnAllAspects = variesOnAllAspects
        }

        private init() {
            self.fieldNames = []
            self.variesOnAllAspects = true
        }
    }
}

extension IETF.RFC.`9110`.Negotiation.Vary {

    public static let all = IETF.RFC.`9110`.Negotiation.Vary()

    public var headerValue: String {
        if variesOnAllAspects {
            return "*"
        }
        return fieldNames.joined(separator: ", ")
    }

    public func includes(_ fieldName: String) -> Bool {
        if variesOnAllAspects {
            return true
        }
        return fieldNames.contains(fieldName.lowercased())
    }

    public func matches(
        requestHeaders: [String: String],
        cachedRequestHeaders: [String: String]
    ) -> Bool {
        if variesOnAllAspects {
            return false
        }

        for fieldName in fieldNames {
            let requestValue = Self.values(of: fieldName, in: requestHeaders)
            let cachedValue = Self.values(of: fieldName, in: cachedRequestHeaders)

            if requestValue != cachedValue {
                return false
            }
        }

        return true
    }

    private static func values(of name: String, in headers: [String: String]) -> [String] {
        headers.filter { $0.key.lowercased() == name }.map { $0.value }.sorted()
    }
}

extension IETF.RFC.`9110`.Negotiation.Vary: CustomStringConvertible {
    public var description: String {
        headerValue
    }
}

extension IETF.RFC.`9110`.Negotiation.Vary: ExpressibleByArrayLiteral {
    public init(arrayLiteral elements: String...) {
        self.init(fieldNames: elements)
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`9110`.Negotiation.Vary: Codable {}
#endif
