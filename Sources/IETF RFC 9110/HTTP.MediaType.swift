extension IETF.RFC.`9110` {

    public typealias MediaType = IETF.RFC.`6838`.MediaType
}

extension IETF.RFC.`6838`.MediaType.Name {

    public static let charset = Self(__unchecked: (), rawValue: "charset")
}

extension IETF.RFC.`6838`.MediaType {

    public func matches(_ range: IETF.RFC.`9110`.MediaRange) -> Bool {
        range.contains(self)
    }

    public var charset: String? {
        parameter(.charset)
    }

    public func with(charset: String) -> Self {
        var result = self
        result.parameters.removeAll { $0.name == .charset }
        result.parameters.append(Parameter(name: .charset, value: charset))
        return result
    }

    public var utf8: Self {
        with(charset: "utf-8")
    }
}
