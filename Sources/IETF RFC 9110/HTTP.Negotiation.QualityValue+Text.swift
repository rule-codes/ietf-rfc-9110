extension IETF.RFC.`9110`.Negotiation.QualityValue {

    init?(text: String) {
        let parts = text.utf8.split(separator: UInt8(ascii: "."), omittingEmptySubsequences: false)
        guard let whole = parts.first, whole.count == 1, parts.count <= 2 else { return nil }
        let fraction = parts.count == 2 ? Array(parts[parts.index(after: parts.startIndex)]) : []
        guard fraction.count <= 3, fraction.allSatisfy({ (0x30...0x39).contains($0) }) else { return nil }
        var thousandths = 0
        for place in 0..<3 {
            thousandths = thousandths * 10 + (place < fraction.count ? Int(fraction[place] - 0x30) : 0)
        }
        switch whole.first {
        case 0x30: self.init(thousandths)
        case 0x31: self.init(1000 + thousandths)
        default: return nil
        }
    }
}
