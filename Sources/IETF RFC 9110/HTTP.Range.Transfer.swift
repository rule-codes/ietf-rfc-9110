public import Byte

extension IETF.RFC.`9110`.Range {

    @frozen public struct Transfer: Hashable, Sendable {

        public let validator: IETF.RFC.`9110`.Representation.Validator

        public let range: Content

        public let bytes: [Byte]

        public init(validator: IETF.RFC.`9110`.Representation.Validator, range: Content, bytes: [Byte]) {
            self.validator = validator
            self.range = range
            self.bytes = bytes
        }
    }
}
