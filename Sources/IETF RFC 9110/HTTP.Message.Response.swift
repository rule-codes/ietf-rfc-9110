import Product_Macro

extension IETF.RFC.`9110`.Message {
    @Memberwise
    @frozen public struct Response<Content> {
        public var status: IETF.RFC.`9110`.Status
        public var reason: IETF.RFC.`9110`.Status.Reason?
        public var headers: IETF.RFC.`9110`.Message.Headers = []
        public var content: Content?
        public var trailers: IETF.RFC.`9110`.Message.Trailers = []
    }
}

extension IETF.RFC.`9110`.Message.Response: Equatable where Content: Equatable {}
extension IETF.RFC.`9110`.Message.Response: Hashable where Content: Hashable {}
extension IETF.RFC.`9110`.Message.Response: Sendable where Content: Sendable {}
