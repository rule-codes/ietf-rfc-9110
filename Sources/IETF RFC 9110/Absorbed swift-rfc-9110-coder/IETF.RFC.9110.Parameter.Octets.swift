#if Coder
    public import Byte
    public import Coder
    public import Cursor

    extension IETF.RFC.`9110`.Parameter {
        @frozen public struct Octets<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }
    }

    extension IETF.RFC.`9110`.Parameter.Octets {
        public typealias Output = [Byte]

        public typealias Failure = IETF.RFC.`9110`.Parameter.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> [Byte] {
            do throws(IETF.RFC.`9110`.Token.Error) {
                return [Byte](utf8: try IETF.RFC.`9110`.Token.Coder<Input, Buffer>().parse(&input).description)
            } catch {
                return try quoted(&input)
            }
        }

        private borrowing func quoted(_ input: inout Input) throws(Failure) -> [Byte] {
            do throws(IETF.RFC.`9110`.QuotedString.Error) {
                return try IETF.RFC.`9110`.QuotedString.Octets<Input, Buffer>().parse(&input)
            } catch {
                throw .invalidValue(error)
            }
        }

        public borrowing func serialize(_ output: [Byte], into buffer: inout Buffer) throws(Failure) {
            if !output.isEmpty, output.allSatisfy({ IETF.RFC.`9110`.Token.isTchar($0.bitPattern) }) {
                buffer.append(contentsOf: output)
                return
            }
            do throws(IETF.RFC.`9110`.QuotedString.Error) {
                try IETF.RFC.`9110`.QuotedString.Octets<Input, Buffer>().serialize(output, into: &buffer)
            } catch {
                throw .invalidValue(error)
            }
        }
    }

    extension IETF.RFC.`9110`.Parameter.Octets: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`9110`.Parameter.Octets: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
