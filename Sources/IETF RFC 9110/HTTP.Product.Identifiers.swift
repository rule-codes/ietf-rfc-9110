extension IETF.RFC.`9110`.Product {

    @frozen public struct Identifiers: Hashable {

        public var first: IETF.RFC.`9110`.Product

        public var rest: [Element]

        public init(_ first: IETF.RFC.`9110`.Product, _ rest: [Element] = []) {
            self.first = first
            self.rest = rest
        }
    }
}

extension IETF.RFC.`9110`.Product.Identifiers {

    public init?(_ value: IETF.RFC.`9110`.Field.Value) {
        var scanner = IETF.RFC.`9110`.Field.Scanner(value)
        scanner.skipWhitespace()
        guard let first = IETF.RFC.`9110`.Product.scan(&scanner) else { return nil }
        var rest: [Element] = []
        while !scanner.isAtEnd {
            guard scanner.skipWhitespace() else { return nil }
            if scanner.isAtEnd { break }
            if scanner.peek() == 0x28 {
                guard let comment = IETF.RFC.`9110`.Comment.scan(&scanner) else { return nil }
                rest.append(.comment(comment))
            } else {
                guard let product = IETF.RFC.`9110`.Product.scan(&scanner) else { return nil }
                rest.append(.product(product))
            }
        }
        self.init(first, rest)
    }
}

extension IETF.RFC.`9110`.Product.Identifiers: CustomStringConvertible {

    public var description: String {
        rest.reduce(into: first.description) { $0 += " \($1)" }
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(products: IETF.RFC.`9110`.Product.Identifiers) {
        self.init(unchecked: products.description)
    }
}

extension IETF.RFC.`9110`.Product.Identifiers: Swift.Sendable {}
