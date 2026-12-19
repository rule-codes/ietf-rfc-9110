public import IETF_RFC_6838

extension IETF.RFC.`6838`.MediaType {

    public init?(_ mediaType: IETF.RFC.`9110`.MediaType) {
        guard var result = try? Self("\(mediaType.type)/\(mediaType.subtype)") else { return nil }
        for (name, value) in mediaType.parameters.sorted(by: { $0.key < $1.key }) {
            guard let name = try? IETF.RFC.`6838`.MediaType.Name(name) else { return nil }
            result.parameters.append(.init(name: name, value: value))
        }
        self = result
    }
}
