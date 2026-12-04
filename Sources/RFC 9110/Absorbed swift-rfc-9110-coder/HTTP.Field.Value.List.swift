#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Either
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.Field.Value {

        public struct List<Element: Coding>: Coding
        where
            Element.Input: Cursor.`Protocol`<Byte, Never> & Copyable & Escapable,
            Element.Buffer: RangeReplaceableCollection<Byte>,
            Element.Output: Copyable & Escapable
        {

            public let element: Element
            public let rejected: (Element.Failure) -> Bool

            public init(_ element: Element, rejected: @escaping (Element.Failure) -> Bool = { _ in false }) {
                self.element = element
                self.rejected = rejected
            }
        }
    }

    extension IETF.RFC.`9110`.Field.Value.List {

        public typealias Input = Element.Input

        public typealias Buffer = Element.Buffer

        public typealias Output = [Element.Output]

        public typealias Failure = IETF.RFC.`9110`.Field.Value.List<Element>.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            IETF.RFC.`9110`.OWS.Coder<Input, Buffer>().parse(&input)

            let mark = input.checkpoint
            do throws(IETF.RFC.`9110`.Field.Value.Delimiter.Error) {
                try IETF.RFC.`9110`.Field.Value.Delimiter.Coder<Input, Buffer>().parse(&input)
            } catch {
                input.seek(to: mark)
            }

            let probe = input.checkpoint
            let hasElement = input.next() != nil
            input.seek(to: probe)
            if !hasElement { return [] }

            do throws(Parser::Many<Input, Element>.Separated<IETF.RFC.`9110`.Field.Value.Delimiter.Coder<Input, Buffer>>.Error) {
                return try Parser::Many.Separated(
                    element,
                    separator: IETF.RFC.`9110`.Field.Value.Delimiter.Coder<Input, Buffer>(),
                    rejected: rejected,
                    separatorRejected: {
                        if case .expectedComma = $0 { return true }
                        return false
                    }
                )
                .parse(&input)
            } catch {
                throw Self.error(error)
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            do throws(Parser::Many<Input, Element>.Separated<IETF.RFC.`9110`.Field.Value.Delimiter.Coder<Input, Buffer>>.Error) {
                try Parser::Many.Separated(
                    element,
                    separator: IETF.RFC.`9110`.Field.Value.Delimiter.Coder<Input, Buffer>(),
                    rejected: rejected,
                    separatorRejected: {
                        if case .expectedComma = $0 { return true }
                        return false
                    }
                )
                .serialize(output, into: &buffer)
            } catch {
                throw Self.error(error)
            }
        }

        static func error(
            _ failure: Parser::Many<Input, Element>.Separated<IETF.RFC.`9110`.Field.Value.Delimiter.Coder<Input, Buffer>>.Error
        ) -> Failure {
            switch failure {
            case .element(let error): .element(error)
            default: .delimiter
            }
        }
    }

    extension IETF.RFC.`9110`.Field.Value {

        public static func tokens(in headerValue: String) -> [String] {
            var input = [Byte](utf8: headerValue)[...]
            let list = List(IETF.RFC.`9110`.Token.coder, rejected: { $0 == .empty })
            do throws(List<IETF.RFC.`9110`.Token.Coder<ArraySlice<Byte>, [Byte]>>.Error) {
                return try list.parse(&input).map(\.description)
            } catch {
                return []
            }
        }

        public static func directives(in headerValue: String) -> [(name: String, value: String?)] {
            var input = [Byte](utf8: headerValue)[...]
            let list = List(IETF.RFC.`9110`.Field.Value.Directive.Coder<ArraySlice<Byte>, [Byte]>())
            do throws(List<IETF.RFC.`9110`.Field.Value.Directive.Coder<ArraySlice<Byte>, [Byte]>>.Error) {
                return try list.parse(&input)
            } catch {
                return []
            }
        }
    }
#endif
