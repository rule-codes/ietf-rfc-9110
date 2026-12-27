#if Coder
    public import Byte
    public import Coder
    public import Cursor

    extension IETF.RFC.`9110`.Parameter {
        @frozen public struct Value<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }
    }

    extension IETF.RFC.`9110`.Parameter.Value {
        public typealias Output = String

        public typealias Failure = IETF.RFC.`9110`.Parameter.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> String {
            do throws(IETF.RFC.`9110`.Token.Error) {
                return try IETF.RFC.`9110`.Token.Coder<Input, Buffer>().parse(&input).description
            } catch {
                return try quoted(&input)
            }
        }

        private borrowing func quoted(_ input: inout Input) throws(Failure) -> String {
            do throws(IETF.RFC.`9110`.QuotedString.Error) {
                return try IETF.RFC.`9110`.QuotedString.Coder<Input, Buffer>().parse(&input)
            } catch {
                throw .invalidValue(error)
            }
        }

        public borrowing func serialize(_ output: String, into buffer: inout Buffer) throws(Failure) {
            if !output.isEmpty, output.utf8.allSatisfy(IETF.RFC.`9110`.Token.isTchar) {
                buffer.append(contentsOf: output.utf8.map(Byte.init(bitPattern:)))
                return
            }
            do throws(IETF.RFC.`9110`.QuotedString.Error) {
                try IETF.RFC.`9110`.QuotedString.Coder<Input, Buffer>().serialize(output, into: &buffer)
            } catch {
                throw .invalidValue(error)
            }
        }
    }
#endif
