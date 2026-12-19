extension IETF.RFC.`9110` {

    @frozen public struct MediaRange: Sendable, Hashable {

        public let type: IETF.RFC.`6838`.MediaType.Name?

        public let subtype: IETF.RFC.`6838`.MediaType.Name?

        public var parameters: [IETF.RFC.`6838`.MediaType.Parameter]

        init(
            __unchecked: Void,
            type: IETF.RFC.`6838`.MediaType.Name?,
            subtype: IETF.RFC.`6838`.MediaType.Name?,
            parameters: [IETF.RFC.`6838`.MediaType.Parameter] = []
        ) {
            self.type = type
            self.subtype = subtype
            self.parameters = parameters
        }
    }
}

extension IETF.RFC.`9110`.MediaRange {

    public static let any = Self(__unchecked: (), type: nil, subtype: nil)

    public init(type: IETF.RFC.`6838`.MediaType.Name) {
        self.init(__unchecked: (), type: type, subtype: nil)
    }

    public init(_ mediaType: IETF.RFC.`6838`.MediaType) {
        self.init(__unchecked: (), type: mediaType.type, subtype: mediaType.subtype, parameters: mediaType.parameters)
    }

    public func contains(_ mediaType: IETF.RFC.`6838`.MediaType) -> Bool {
        guard let type else { return true }
        guard type == mediaType.type else { return false }
        guard let subtype else { return true }
        return subtype == mediaType.subtype
    }

    public var specificity: Int {
        type == nil ? 0 : subtype == nil ? 1 : 2
    }
}

extension IETF.RFC.`9110`.MediaRange: CustomStringConvertible {

    public var description: String {
        var result = "\(type?.description ?? "*")/\(subtype?.description ?? "*")"
        for parameter in parameters {
            result += "; \(parameter)"
        }
        return result
    }
}
