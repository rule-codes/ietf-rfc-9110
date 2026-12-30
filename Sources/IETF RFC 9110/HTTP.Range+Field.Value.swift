import Cardinal

extension IETF.RFC.`9110`.Range {

    public init?(_ value: IETF.RFC.`9110`.Field.Value) {
        let text = value.text
        guard value.isText, let equals = text.utf8.firstIndex(of: UInt8(ascii: "=")),
            let unit = Unit(String(text[..<equals]))
        else { return nil }
        var specs: [Spec] = []
        for element in text[text.utf8.index(after: equals)...].utf8.split(separator: UInt8(ascii: ",")) {
            let element = Self.trimmed(Substring(element))
            guard !element.isEmpty else { continue }
            guard let spec = Self.spec(element) else { return nil }
            specs.append(spec)
        }
        self.init(unit: unit, specs: specs)
    }

    static func trimmed(_ text: Substring) -> Substring {
        var text = text
        while let first = text.utf8.first, first == 0x20 || first == 0x09 { text = Substring(text.utf8.dropFirst()) }
        while let last = text.utf8.last, last == 0x20 || last == 0x09 { text = Substring(text.utf8.dropLast()) }
        return text
    }

    private static func spec(_ element: Substring) -> Spec? {
        if let hyphen = element.utf8.firstIndex(of: UInt8(ascii: "-")) {
            let head = element[..<hyphen]
            let tail = element[element.utf8.index(after: hyphen)...]
            if head.isEmpty, let suffix = Numeral(tail) {
                return .suffix(length: suffix.saturated)
            }
            if let first = Numeral(head) {
                let last = Numeral(tail)
                if tail.isEmpty || last != nil {
                    if let last, last < first { return nil }
                    return Spec.IntRange(first: first.saturated, last: last?.saturated).map(Spec.int)
                }
            }
        }
        return Spec.Other(String(element)).map(Spec.other)
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(range: IETF.RFC.`9110`.Range) {
        let set = range.specs.map { spec in
            switch spec {
            case .int(let range): "\(range.first)-\(range.last.map { $0.description } ?? "")"
            case .suffix(let length): "-\(length)"
            case .other(let other): other.description
            }
        }
        self.init(unchecked: "\(range.unit)=\(set.joined(separator: ","))")
    }
}
