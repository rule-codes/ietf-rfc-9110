#if Coder
    public import Byte
    public import Cursor

    extension IETF.RFC.`9110`.Parameter {
        struct Separators<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>> {
        }
    }

    extension IETF.RFC.`9110`.Parameter.Separators {
        func parse(_ input: inout Input) -> Bool {
            var found = false
            while true {
                let mark = input.checkpoint
                _ = IETF.RFC.`9110`.Whitespace.skip(&input)
                guard let byte = input.next(), byte.bitPattern == 0x3B else {
                    input.seek(to: mark)
                    break
                }
                found = true
            }
            if found {
                _ = IETF.RFC.`9110`.Whitespace.skip(&input)
            }
            return found
        }
    }
#endif
