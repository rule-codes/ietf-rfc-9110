#if Byteranges
    public import IETF_RFC_2046
    public import IETF_RFC_9110

    extension IETF.RFC.`9110`.Range {

        public struct Byteranges: Hashable, Sendable {

            public let parts: [Part]

            public init?(parts: [Part]) {
                guard !parts.isEmpty else { return nil }
                self.parts = parts
            }
        }
    }

    extension IETF.RFC.`9110`.Range.Byteranges {

        public static func mediaType(boundary: IETF.RFC.`2046`.Boundary) -> IETF.RFC.`9110`.MediaType {
            IETF.RFC.`9110`.MediaType(
                type: .multipart,
                subtype: .init(__unchecked: (), rawValue: "byteranges"),
                parameters: [.init(name: .init(__unchecked: (), rawValue: "boundary"), value: boundary.description)]
            )
        }
    }
#endif
