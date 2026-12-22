extension IETF.RFC.`9110`.Field {

    @frozen public enum Error: Swift::Error {
        case invalidFieldName(Name.Error)

        case invalidFieldValue(value: String, reason: String)
    }
}

extension IETF.RFC.`9110`.Field.Error: Swift.Equatable {}
extension IETF.RFC.`9110`.Field.Error: Swift.Hashable {}
