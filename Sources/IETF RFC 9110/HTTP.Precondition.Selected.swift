extension IETF.RFC.`9110`.Precondition {

    @frozen public struct Selected: Equatable, Hashable {
        public var entityTag: IETF.RFC.`9110`.Representation.Validator.EntityTag?

        public var modification: Modification?

        public init(
            entityTag: IETF.RFC.`9110`.Representation.Validator.EntityTag? = nil,
            modification: Modification? = nil
        ) {
            self.entityTag = entityTag
            self.modification = modification
        }
    }
}
