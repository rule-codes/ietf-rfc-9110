#if Coder
    public import Byte
    public import Coder
    public import Cursor
    public import IETF_RFC_6838
    import Repetition
    import Cardinal
    import Either
    import Pair
    import Parser
    import Serializer

    extension IETF.RFC.`6838`.MediaType {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }
    }
#endif
