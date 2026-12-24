extension IETF.RFC.`9110`.Range {

    @frozen public struct Accept: Hashable, Sendable {

        public let units: [Unit]

        public init?(_ units: [Unit]) {
            guard !units.isEmpty else { return nil }
            self.units = units
        }

        private init(unchecked units: [Unit]) {
            self.units = units
        }
    }
}

extension IETF.RFC.`9110`.Range.Accept {

    public static var bytes: Self { Self(unchecked: [.bytes]) }

    public static var none: Self { Self(unchecked: [.none]) }

    public init?(_ value: IETF.RFC.`9110`.Field.Value) {
        var units: [IETF.RFC.`9110`.Range.Unit] = []
        for element in value.text.utf8.split(separator: UInt8(ascii: ",")) {
            let element = IETF.RFC.`9110`.Range.trimmed(Substring(element))
            guard !element.isEmpty else { continue }
            guard let unit = IETF.RFC.`9110`.Range.Unit(String(element)) else { return nil }
            units.append(unit)
        }
        self.init(units)
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(acceptRanges: IETF.RFC.`9110`.Range.Accept) {
        self.init(unchecked: acceptRanges.units.map(\.description).joined(separator: ", "))
    }
}
