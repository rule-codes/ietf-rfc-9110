extension IETF.RFC.`9110` {

    @frozen public struct Range: Hashable, Sendable {

        public let unit: Unit

        public let specs: [Spec]

        public init?(unit: Unit, specs: [Spec]) {
            guard !specs.isEmpty, unit != .none else { return nil }
            if unit == .bytes, specs.contains(where: \.isOther) { return nil }
            self.unit = unit
            self.specs = specs
        }
    }
}
