#if Coder
    import Byte
    import Coder
    import Cursor
    import Either
    import Pair
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.Authentication.Credentials.Remainder {
        struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
        }
    }

    extension IETF.RFC.`9110`.Authentication.Credentials.Remainder.Coder {
        typealias Output = String

        typealias Failure = IETF.RFC.`9110`.Authentication.Credentials.Remainder.Error

        borrowing func parse(_ input: inout Input) throws(Failure) -> String {
            var bytes: [UInt8] = []
            while let byte = input.next() {
                bytes.append(byte.bitPattern)
            }
            while let last = bytes.last, last == 0x20 || last == 0x09 {
                bytes.removeLast()
            }
            guard !bytes.isEmpty else { throw .empty }
            return String(decoding: bytes, as: UTF8.self)
        }

        borrowing func serialize(_ output: String, into buffer: inout Buffer) throws(Failure) {
            guard !output.isEmpty else { throw .empty }
            buffer.append(contentsOf: output.utf8.lazy.map(Byte.init(bitPattern:)))
        }
    }
#endif
