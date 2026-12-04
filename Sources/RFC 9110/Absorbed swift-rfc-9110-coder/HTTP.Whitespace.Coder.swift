#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`9110` {

        public enum OWS {}
    }

    extension IETF.RFC.`9110` {

        public enum RWS {}
    }

    extension IETF.RFC.`9110`.OWS {

        public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public typealias Output = Void

            public typealias Failure = Never

            public let canonical: [Byte]

            public init(canonical: [Byte] = []) {
                self.canonical = canonical
            }

            public borrowing func parse(_ input: inout Input) {
                _ = IETF.RFC.`9110`.Whitespace.skip(&input)
            }

            public borrowing func serialize(_ output: Void, into buffer: inout Buffer) {
                buffer.append(contentsOf: canonical)
            }
        }
    }

    extension IETF.RFC.`9110`.RWS {

        public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public typealias Output = Void

            public typealias Failure = Error

            public let canonical: [Byte]

            public init(canonical: [Byte] = [Byte(bitPattern: 0x20)]) {
                self.canonical = canonical
            }

            public borrowing func parse(_ input: inout Input) throws(Error) {
                guard IETF.RFC.`9110`.Whitespace.skip(&input) > 0 else { throw .expectedWhitespace }
            }

            public borrowing func serialize(_ output: Void, into buffer: inout Buffer) throws(Failure) {
                buffer.append(contentsOf: canonical)
            }
        }
    }

    extension IETF.RFC.`9110`.RWS {

        public enum Error: Swift::Error, Equatable {
            case expectedWhitespace
        }
    }
#endif
