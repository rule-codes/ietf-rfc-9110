#if Coder
    import Byte
    import Coder
    import Cursor
    import Either
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.Field.Value.Directive {

        struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            typealias Output = (name: String, value: String?)

            typealias Failure = IETF.RFC.`9110`.Token.Error

            borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
                let name = try IETF.RFC.`9110`.Token.Coder<Input, Buffer>().parse(&input)

                let mark = input.checkpoint
                IETF.RFC.`9110`.OWS.Coder<Input, Buffer>().parse(&input)
                guard let equals = input.next(), equals.bitPattern == 0x3D else {
                    input.seek(to: mark)
                    return (name: name.rawValue, value: nil)
                }
                IETF.RFC.`9110`.OWS.Coder<Input, Buffer>().parse(&input)

                let beforeValue = input.checkpoint
                if let quoted = try? IETF.RFC.`9110`.QuotedString.Coder<Input, Buffer>().parse(&input) {
                    return (name: name.rawValue, value: quoted)
                }
                input.seek(to: beforeValue)
                if let token = try? IETF.RFC.`9110`.Token.Coder<Input, Buffer>().parse(&input) {
                    return (name: name.rawValue, value: token.rawValue)
                }
                input.seek(to: mark)
                return (name: name.rawValue, value: nil)
            }

            borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
                try IETF.RFC.`9110`.Token.Coder<Input, Buffer>().serialize(IETF.RFC.`9110`.Token(unchecked: output.name), into: &buffer)
                guard let value = output.value else { return }
                buffer.append(Byte(bitPattern: 0x3D))
                do throws(IETF.RFC.`9110`.Token.Error) {
                    try IETF.RFC.`9110`.Token.Coder<Input, Buffer>().serialize(IETF.RFC.`9110`.Token(unchecked: value), into: &buffer)
                } catch {
                    try? IETF.RFC.`9110`.QuotedString.Coder<Input, Buffer>().serialize(value, into: &buffer)
                }
            }
        }
    }
#endif
