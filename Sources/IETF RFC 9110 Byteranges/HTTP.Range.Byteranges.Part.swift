#if Byteranges
    public import Byte
    public import IETF_RFC_9110

    extension IETF.RFC.`9110`.Range.Byteranges {

        public struct Part: Hashable, Sendable {

            public let contentType: IETF.RFC.`9110`.Field.Value?

            public let contentRange: IETF.RFC.`9110`.Field.Value

            public let content: [Byte]

            public init(
                contentType: IETF.RFC.`9110`.Field.Value?,
                contentRange: IETF.RFC.`9110`.Field.Value,
                content: [Byte]
            ) {
                self.contentType = contentType
                self.contentRange = contentRange
                self.content = content
            }

            public init(
                contentType: IETF.RFC.`9110`.MediaType?,
                range: IETF.RFC.`9110`.Range.Content,
                content: [Byte]
            ) {
                self.init(
                    contentType: contentType.map { .init(unchecked: $0.description) },
                    contentRange: .init(contentRange: range),
                    content: content
                )
            }
        }
    }

    extension IETF.RFC.`9110`.Range.Byteranges.Part {

        public var range: IETF.RFC.`9110`.Range.Content? {
            .init(contentRange)
        }
    }
#endif
