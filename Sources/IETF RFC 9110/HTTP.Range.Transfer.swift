public import Byte

extension IETF.RFC.`9110`.Range {

    @frozen public struct Transfer: Hashable {

        public let validator: IETF.RFC.`9110`.Representation.Validator

        public let range: Content

        public let bytes: [Byte]

        public let status: IETF.RFC.`9110`.Status

        public let headers: IETF.RFC.`9110`.Message.Headers

        public init(
            validator: IETF.RFC.`9110`.Representation.Validator,
            range: Content,
            bytes: [Byte],
            status: IETF.RFC.`9110`.Status = .partialContent,
            headers: IETF.RFC.`9110`.Message.Headers = []
        ) {
            self.validator = validator
            self.range = range
            self.bytes = bytes
            self.status = status
            self.headers = headers
        }
    }
}
