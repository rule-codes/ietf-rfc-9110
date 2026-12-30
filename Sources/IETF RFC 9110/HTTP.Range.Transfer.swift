public import Byte
import Product_Macro

extension IETF.RFC.`9110`.Range {

    @Memberwise
    @frozen public struct Transfer: Hashable {

        public let validator: IETF.RFC.`9110`.Representation.Validator

        public let range: Content

        public let bytes: [Byte]

        @Default(IETF.RFC.`9110`.Status.partialContent)
        public let status: IETF.RFC.`9110`.Status

        @Default([])
        public let headers: IETF.RFC.`9110`.Message.Headers
    }
}
