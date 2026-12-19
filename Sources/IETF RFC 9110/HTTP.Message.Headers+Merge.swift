extension IETF.RFC.`9110`.Message.Headers {

    public enum Side: Sendable, Hashable {
        case first
        case later
    }

    public func merging(
        _ later: Self,
        onlyOnce: Set<IETF.RFC.`9110`.Field.Name>,
        keeping side: Side
    ) -> Self {
        var result = [IETF.RFC.`9110`.Field]()
        result.reserveCapacity(fields.count + later.fields.count)
        for field in fields {
            if onlyOnce.contains(field.name), side == .later, later.contains(field.name) {
                continue
            }
            result.append(field)
        }
        for field in later.fields {
            if onlyOnce.contains(field.name), side == .first, self.contains(field.name) {
                continue
            }
            result.append(field)
        }
        return Self(result)
    }

    private func contains(_ name: IETF.RFC.`9110`.Field.Name) -> Bool {
        fields.contains { $0.name == name }
    }
}
