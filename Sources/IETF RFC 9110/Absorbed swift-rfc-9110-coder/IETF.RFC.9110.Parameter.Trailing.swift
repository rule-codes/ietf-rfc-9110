#if Coder
    public import Byte
    public import Coder
    public import Cursor

    extension IETF.RFC.`9110`.Parameter {
        struct Trailing<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
        }
    }

    extension IETF.RFC.`9110`.Parameter.Trailing {
        typealias Output = Void

        typealias Failure = Never

        borrowing func parse(_ input: inout Input) {
            _ = IETF.RFC.`9110`.Parameter.Separators<Input, Buffer>().parse(&input)
        }

        borrowing func serialize(_ output: Void, into buffer: inout Buffer) {}
    }
#endif
