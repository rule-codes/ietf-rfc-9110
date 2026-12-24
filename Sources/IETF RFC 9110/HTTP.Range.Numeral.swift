import Cardinal

extension IETF.RFC.`9110`.Range {

    struct Numeral {

        private let digits: Substring

        init?(_ text: Substring) {
            guard !text.isEmpty, text.utf8.allSatisfy({ (0x30...0x39).contains($0) }) else { return nil }
            self.digits = text.drop(while: { $0 == "0" })
        }
    }
}

extension IETF.RFC.`9110`.Range.Numeral {

    var exact: Cardinal? {
        digits.isEmpty ? .zero : Cardinal(String(digits))
    }

    var saturated: Cardinal {
        exact ?? .max
    }
}

extension IETF.RFC.`9110`.Range.Numeral: Comparable {

    static func < (lhs: Self, rhs: Self) -> Bool {
        let (left, right) = (lhs.digits.utf8.count, rhs.digits.utf8.count)
        return left == right ? lhs.digits.utf8.lexicographicallyPrecedes(rhs.digits.utf8) : left < right
    }
}
