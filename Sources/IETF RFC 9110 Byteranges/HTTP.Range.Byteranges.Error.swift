#if Byteranges
    public import IETF_RFC_2046
    public import IETF_RFC_9110

    extension IETF.RFC.`9110`.Range.Byteranges {

        // UNFROZEN: the failures grow with the checks made on the content.
        public enum Error: Swift::Error, Hashable {

            case boundaryInContent

            case write(IETF.RFC.`2046`.Multipart.Writer.Error)

            case read(IETF.RFC.`2046`.Multipart.Reader.Error)

            case missingContentRange

            case noPart
        }
    }
#endif
