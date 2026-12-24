#if Coder
    import Byte
    import Coder
    import Cursor

    extension IETF.RFC.`9110`.Authentication {

        enum Reader<Input: Cursor.`Protocol`<Byte, Never>> {}
    }

    extension IETF.RFC.`9110`.Authentication.Reader {

        static func scheme(_ input: inout Input) throws(IETF.RFC.`9110`.Authentication.Error) -> IETF.RFC.`9110`.Authentication.Scheme {
            _ = IETF.RFC.`9110`.Whitespace.skip(&input)
            do throws(IETF.RFC.`9110`.Token.Error) {
                return .init(try IETF.RFC.`9110`.Token.Coder<Input, [Byte]>().parse(&input).description)
            } catch {
                throw .expectedScheme(error)
            }
        }

        static func payload(_ input: inout Input) throws(IETF.RFC.`9110`.Authentication.Error) -> IETF.RFC.`9110`.Authentication.Payload {
            guard consume(0x20, &input) else { return .empty }
            _ = IETF.RFC.`9110`.Whitespace.skip(&input)
            let start = input.checkpoint
            if let token68 = token68(&input) { return .token68(token68) }
            input.seek(to: start)
            return .parameters(try parameters(&input))
        }

        static func parameters(_ input: inout Input) throws(IETF.RFC.`9110`.Authentication.Error) -> IETF.RFC.`9110`.Authentication.Parameters {
            var parameters = IETF.RFC.`9110`.Authentication.Parameters()
            _ = IETF.RFC.`9110`.Whitespace.skip(&input)
            if let first = try parameter(&input) {
                try append(first, to: &parameters)
            } else if !isElementEnd(&input) {
                return parameters
            }
            var mark = input.checkpoint
            while true {
                _ = IETF.RFC.`9110`.Whitespace.skip(&input)
                guard consume(0x2C, &input) else { break }
                _ = IETF.RFC.`9110`.Whitespace.skip(&input)
                if let next = try parameter(&input) {
                    try append(next, to: &parameters)
                    mark = input.checkpoint
                } else if !isElementEnd(&input) {
                    break
                }
            }
            if !isAtEnd(&input) {
                input.seek(to: mark)
            }
            return parameters
        }

        static func isAtEnd(_ input: inout Input) -> Bool {
            let mark = input.checkpoint
            let byte = input.next()
            input.seek(to: mark)
            return byte == nil
        }

        static func isElementEnd(_ input: inout Input) -> Bool {
            let mark = input.checkpoint
            let byte = input.next()
            input.seek(to: mark)
            guard let byte else { return true }
            return byte.bitPattern == 0x2C
        }

        static func consume(_ expected: UInt8, _ input: inout Input) -> Bool {
            let mark = input.checkpoint
            guard let byte = input.next(), byte.bitPattern == expected else {
                input.seek(to: mark)
                return false
            }
            return true
        }

        private static func append(
            _ parameter: IETF.RFC.`9110`.Parameter,
            to parameters: inout IETF.RFC.`9110`.Authentication.Parameters
        ) throws(IETF.RFC.`9110`.Authentication.Error) {
            do throws(IETF.RFC.`9110`.Authentication.Parameters.Error) {
                try parameters.append(parameter)
            } catch {
                throw .invalidParameters(error)
            }
        }

        private static func parameter(_ input: inout Input) throws(IETF.RFC.`9110`.Authentication.Error) -> IETF.RFC.`9110`.Parameter? {
            let start = input.checkpoint
            let name: IETF.RFC.`9110`.Token
            do throws(IETF.RFC.`9110`.Token.Error) {
                name = try IETF.RFC.`9110`.Token.Coder<Input, [Byte]>().parse(&input)
            } catch {
                input.seek(to: start)
                return nil
            }
            _ = IETF.RFC.`9110`.Whitespace.skip(&input)
            guard consume(0x3D, &input) else {
                input.seek(to: start)
                return nil
            }
            _ = IETF.RFC.`9110`.Whitespace.skip(&input)
            do throws(IETF.RFC.`9110`.Parameter.Error) {
                let value = try IETF.RFC.`9110`.Parameter.Value<Input, [Byte]>().parse(&input)
                return IETF.RFC.`9110`.Parameter(name: name, value: value)
            } catch {
                throw .invalidValue(error)
            }
        }

        private static func token68(_ input: inout Input) -> IETF.RFC.`9110`.Authentication.Token68? {
            var bytes: [UInt8] = []
            var padded = false
            while true {
                let mark = input.checkpoint
                guard let byte = input.next()?.bitPattern,
                    (byte == 0x3D && !bytes.isEmpty)
                        || (!padded && IETF.RFC.`9110`.Authentication.Token68.isContent(byte))
                else {
                    input.seek(to: mark)
                    break
                }
                padded = byte == 0x3D
                bytes.append(byte)
            }
            guard !bytes.isEmpty else { return nil }
            let end = input.checkpoint
            _ = IETF.RFC.`9110`.Whitespace.skip(&input)
            guard isElementEnd(&input) else { return nil }
            input.seek(to: end)
            return .init(unchecked: String(decoding: bytes, as: UTF8.self))
        }
    }
#endif
