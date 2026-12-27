#if Coder
    import Byte
    import Coder
    import Cursor

    extension IETF.RFC.`9110`.Field.Value.Directive {

        struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
        }
    }

    extension IETF.RFC.`9110`.Field.Value.Directive.Coder {

        typealias Output = (name: String, value: String?)

        typealias Failure = IETF.RFC.`9110`.Token.Error

        borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let name = try IETF.RFC.`9110`.Token.Coder<Input, Buffer>().parse(&input).description

            let mark = input.checkpoint
            IETF.RFC.`9110`.OWS.Coder<Input, Buffer>().parse(&input)
            guard let equals = input.next(), equals.bitPattern == 0x3D else {
                input.seek(to: mark)
                return (name: name, value: nil)
            }
            IETF.RFC.`9110`.OWS.Coder<Input, Buffer>().parse(&input)

            let beforeValue = input.checkpoint
            do throws(IETF.RFC.`9110`.QuotedString.Error) {
                let quoted = try IETF.RFC.`9110`.QuotedString.Coder<Input, Buffer>().parse(&input)
                return (name: name, value: quoted)
            } catch {
                input.seek(to: beforeValue)
            }
            do throws(IETF.RFC.`9110`.Token.Error) {
                let token = try IETF.RFC.`9110`.Token.Coder<Input, Buffer>().parse(&input)
                return (name: name, value: token.description)
            } catch {
                input.seek(to: mark)
            }
            return (name: name, value: nil)
        }

        borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            try IETF.RFC.`9110`.Token.Coder<Input, Buffer>().serialize(IETF.RFC.`9110`.Token(unchecked: output.name), into: &buffer)
            guard let value = output.value else { return }
            buffer.append(Byte(bitPattern: 0x3D))
            do throws(IETF.RFC.`9110`.Token.Error) {
                var token = Buffer()
                try IETF.RFC.`9110`.Token.Coder<Input, Buffer>().serialize(IETF.RFC.`9110`.Token(unchecked: value), into: &token)
                buffer.append(contentsOf: token)
            } catch {
                let unwritable = error
                do throws(IETF.RFC.`9110`.QuotedString.Error) {
                    try IETF.RFC.`9110`.QuotedString.Coder<Input, Buffer>().serialize(value, into: &buffer)
                } catch {
                    throw unwritable
                }
            }
        }
    }
#endif
