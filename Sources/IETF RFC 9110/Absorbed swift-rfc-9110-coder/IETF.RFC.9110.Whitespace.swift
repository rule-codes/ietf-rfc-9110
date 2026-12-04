#if Coder
    import Byte
    import Coder
    import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`9110` {

        enum Whitespace {}
    }

    extension IETF.RFC.`9110`.Whitespace {

        static func isWhitespace(_ byte: Byte) -> Bool {
            byte.bitPattern == 0x20 || byte.bitPattern == 0x09
        }

        static func skip<Input: Cursor.`Protocol`<Byte, Never>>(_ input: inout Input) -> Int {
            var count = 0
            while true {
                let mark = input.checkpoint
                guard let byte = input.next(), isWhitespace(byte) else {
                    input.seek(to: mark)
                    return count
                }
                count += 1
            }
        }
    }
#endif
