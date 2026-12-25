extension IETF.RFC.`9110`.Product.Identifiers {

    @frozen public enum Element: Hashable {
        case product(IETF.RFC.`9110`.Product)
        case comment(IETF.RFC.`9110`.Comment)
    }
}

extension IETF.RFC.`9110`.Product.Identifiers.Element: CustomStringConvertible {

    public var description: String {
        switch self {
        case .product(let product): product.description
        case .comment(let comment): comment.description
        }
    }
}

extension IETF.RFC.`9110`.Product.Identifiers.Element: Swift.Sendable {}
