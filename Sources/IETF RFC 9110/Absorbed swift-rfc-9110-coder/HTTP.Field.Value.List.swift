#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.Field.Value {

        @frozen public struct List<Element: Coding>: Coding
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

        public typealias Output = [Element.Output]

        public typealias Failure = IETF.RFC.`9110`.Field.Value.List<Element>.Error

        public borrowing func parse(_ input: inout Element.Input) throws(Failure) -> Output {
            IETF.RFC.`9110`.OWS.Coder<Input, Buffer>().parse(&input)

            let mark = input.checkpoint
            do throws(IETF.RFC.`9110`.Field.Value.Delimiter.Error) {
                try IETF.RFC.`9110`.Field.Value.Delimiter.Coder<Input, Buffer>().parse(&input)
            } catch {
                input.seek(to: mark)
            }

            var last = input.checkpoint
            var output: Output = []
            while true {
                let probe = input.checkpoint
                let hasElement = input.next() != nil
                input.seek(to: probe)
                if !hasElement { return output }

                do throws(Element.Failure) {
                    output.append(try element.parse(&input))
                } catch {
                    guard !output.isEmpty, rejected(error) else { throw .element(error) }
                    input.seek(to: last)
                    return output
                }

                guard output.count == 1 || input.checkpoint != last else {
                    input.seek(to: last)
                    throw .delimiter
                }
                last = input.checkpoint
                do throws(IETF.RFC.`9110`.Field.Value.Delimiter.Error) {
                    try IETF.RFC.`9110`.Field.Value.Delimiter.Coder<Input, Buffer>().parse(&input)
                } catch {
                    input.seek(to: last)
                    return output
                }
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Element.Buffer) throws(Failure) {
            for (index, value) in output.enumerated() {
                if index > 0 {
                    do throws(IETF.RFC.`9110`.Field.Value.Delimiter.Error) {
                        try IETF.RFC.`9110`.Field.Value.Delimiter.Coder<Input, Buffer>()
                            .serialize((), into: &buffer)
                    } catch {
                        throw .delimiter
                    }
                }
                do throws(Element.Failure) {
                    try element.serialize(value, into: &buffer)
                } catch {
                    throw .element(error)
                }
            }
        }
    }

    extension IETF.RFC.`9110`.Field.Value {

        public static func tokens(in headerValue: String) -> [String] {
            var input = ArraySlice([Byte](utf8: headerValue))
            let list = List(IETF.RFC.`9110`.Token.coder, rejected: { $0 == .empty })
            do throws(List<IETF.RFC.`9110`.Token.Coder<ArraySlice<Byte>, [Byte]>>.Error) {
                return try list.parse(&input).map(\.description)
            } catch {
                return []
            }
        }

        public static func directives(in headerValue: String) -> [(name: String, value: String?)] {
            var input = ArraySlice([Byte](utf8: headerValue))
            let list = List(IETF.RFC.`9110`.Field.Value.Directive.Coder<ArraySlice<Byte>, [Byte]>())
            do throws(List<IETF.RFC.`9110`.Field.Value.Directive.Coder<ArraySlice<Byte>, [Byte]>>.Error) {
                return try list.parse(&input)
            } catch {
                return []
            }
        }
    }
#endif
