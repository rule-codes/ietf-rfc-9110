#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Repetition
    import Cardinal
    import Either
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

            let probe = input.checkpoint
            let hasElement = input.next() != nil
            input.seek(to: probe)
            if !hasElement { return [] }

            return try items.parse(&input)
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Element.Buffer) throws(Failure) {
            try items.serialize(output, into: &buffer)
        }

        var items:
            some Coding
                & Parsing<Input, Output, Failure>
                & Serializing<Output, Buffer, Failure>
        {
            let rejected = rejected
            return Repetition(0..., operation: element.failure { Failure.element($0) })
                .coder(
                    separatedBy: IETF.RFC.`9110`.Field.Value.Delimiter.Coder<Input, Buffer>()
                        .failure { _ in Failure.delimiter },
                    rejected: { failure in
                        switch failure {
                        case .element(let error): rejected(error)
                        case .delimiter: true
                        }
                    },
                    failure: { _ in .delimiter }
                )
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
