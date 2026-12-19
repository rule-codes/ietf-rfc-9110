public import IETF_RFC_6838

extension IETF.RFC.`9110`.MediaType {

    public init(_ mediaType: IETF.RFC.`6838`.MediaType) {
        var parameters: [String: String] = [:]
        for parameter in mediaType.parameters {
            parameters[parameter.name.description] = parameter.value
        }
        self.init(mediaType.type.description, mediaType.subtype.description, parameters: parameters)
    }
}
