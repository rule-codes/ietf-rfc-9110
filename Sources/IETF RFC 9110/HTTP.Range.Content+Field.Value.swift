import Cardinal

extension IETF.RFC.`9110`.Range.Content {

    public init?(_ value: IETF.RFC.`9110`.Field.Value) {
        let text = value.text.utf8
        guard let space = text.firstIndex(of: 0x20),
            let unit = IETF.RFC.`9110`.Range.Unit(String(Substring(text[..<space])))
        else { return nil }
        let response = Substring(text[text.index(after: space)...])
        guard let solidus = response.utf8.firstIndex(of: UInt8(ascii: "/")) else { return nil }
        let range = response[..<solidus]
        let complete = response[response.utf8.index(after: solidus)...]
        let length = IETF.RFC.`9110`.Range.Numeral(complete)?.exact
        guard length != nil || complete == "*" else { return nil }

        if range == "*" {
            guard let length else { return nil }
            self.init(unit: unit, unsatisfied: length)
            return
        }
        guard let hyphen = range.utf8.firstIndex(of: UInt8(ascii: "-")),
            let first = IETF.RFC.`9110`.Range.Numeral(range[..<hyphen])?.exact,
            let last = IETF.RFC.`9110`.Range.Numeral(range[range.utf8.index(after: hyphen)...])?.exact,
            first <= last
        else { return nil }
        self.init(unit: unit, positions: first...last, completeLength: length)
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(contentRange: IETF.RFC.`9110`.Range.Content) {
        let range = contentRange.positions.map { "\($0.lowerBound)-\($0.upperBound)" } ?? "*"
        let length = contentRange.completeLength.map { $0.description } ?? "*"
        self.init(unchecked: "\(contentRange.unit) \(range)/\(length)")
    }
}
