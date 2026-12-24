import Product_Macro

extension IETF.RFC.`9110`.Message {
    @Memberwise
    @frozen public struct Request<Content> {
        public var method: IETF.RFC.`9110`.Method
        public var target: IETF.RFC.`9110`.Target
        public var headers: IETF.RFC.`9110`.Message.Headers = []
        public var content: Content?
        public var trailers: IETF.RFC.`9110`.Message.Trailers = []
    }
}

extension IETF.RFC.`9110`.Message.Request: Equatable where Content: Equatable {}
extension IETF.RFC.`9110`.Message.Request: Hashable where Content: Hashable {}
extension IETF.RFC.`9110`.Message.Request: Sendable where Content: Sendable {}
