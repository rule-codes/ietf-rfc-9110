#if Coder
    public import Byte
    public import Coder
    public import Cursor
    public import IETF_RFC_6838
    import Repetition
    import Cardinal
    import Either
    import Pair
    import Parser
    import Serializer

    extension IETF.RFC.`9110`.MediaRange {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`9110`.MediaRange.Coder {
        public typealias Failure = IETF.RFC.`9110`.MediaRange.Error

        @Coder::Coder.Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, IETF.RFC.`9110`.MediaRange, Failure>
                & Serializing<IETF.RFC.`9110`.MediaRange, Buffer, Failure>
        {
            Coder::Coder.Witness(Input.self, Buffer.self) {
                IETF.RFC.`9110`.OWS.Coder()
                IETF.RFC.`9110`.Token.Coder()
                Coder::Coder.First.Literal<Input, Buffer>([Byte](utf8: "/"))
                IETF.RFC.`9110`.Token.Coder()
                Repetition(0..., operation: IETF.RFC.`9110`.Parameter.Prefixed())
                    .coder(
                        rejected: {
                            if case .expectedPrefix = $0 { return true }
                            return false
                        },
                        failure: { _ in .expectedName(.empty) }
                    )
            }
            .failure { failure -> Failure in
                switch failure {
                case .left(.left(.left(let error))): .expectedType(error)
                case .left(.left(.right)): .expectedSlash
                case .left(.right(let error)): .expectedSubtype(error)
                case .right(let error): .invalidParameter(error)
                }
            }
            .map(
                to: { output throws(Failure) in
                    try IETF.RFC.`9110`.MediaRange(
                        type: output.first.first.description,
                        subtype: output.first.second.description,
                        parameters: output.second
                    )
                },
                from: { range throws(Failure) in
                    .init(
                        .init(
                            IETF.RFC.`9110`.Token(unchecked: range.type?.description ?? "*"),
                            IETF.RFC.`9110`.Token(unchecked: range.subtype?.description ?? "*")
                        ),
                        range.parameters.map {
                            IETF.RFC.`9110`.Parameter(name: IETF.RFC.`9110`.Token(unchecked: $0.name.description), value: $0.value)
                        }
                    )
                }
            )
        }
    }

    extension IETF.RFC.`9110`.MediaRange {
        init(type: String, subtype: String, parameters: [IETF.RFC.`9110`.Parameter]) throws(Error) {
            guard type != "*" || subtype == "*" else { throw .wildcard }
            do throws(IETF.RFC.`6838`.MediaType.Name.Error) {
                var named: [IETF.RFC.`6838`.MediaType.Parameter] = []
                for parameter in parameters {
                    named.append(.init(name: try .init(parameter.name.description), value: parameter.value))
                }
                self.init(
                    __unchecked: (),
                    type: type == "*" ? nil : try .init(type),
                    subtype: subtype == "*" ? nil : try .init(subtype),
                    parameters: named
                )
            } catch {
                throw .invalidName(error)
            }
        }

        public static func parse(_ string: String) -> Self? {
            var input = [Byte](utf8: string)[...]
            do throws(Error) {
                return try coder.parse(&input)
            } catch {
                return nil
            }
        }
    }

    extension IETF.RFC.`6838`.MediaType {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`6838`.MediaType.Coder {
        public typealias Failure = IETF.RFC.`9110`.MediaRange.Error

        @Coder::Coder.Builder<Input, Buffer>
        public var body:
            some Coding
                & Parsing<Input, IETF.RFC.`6838`.MediaType, Failure>
                & Serializing<IETF.RFC.`6838`.MediaType, Buffer, Failure>
        {
            IETF.RFC.`9110`.MediaRange.Coder<Input, Buffer>()
                .map(
                    to: { range throws(Failure) in
                        guard let type = range.type, let subtype = range.subtype else { throw .wildcard }
                        return IETF.RFC.`6838`.MediaType(type: type, subtype: subtype, parameters: range.parameters)
                    },
                    from: { mediaType throws(Failure) in IETF.RFC.`9110`.MediaRange(mediaType) }
                )
        }
    }

    extension IETF.RFC.`6838`.MediaType {
        public static func parse(_ string: String) -> Self? {
            var input = [Byte](utf8: string)[...]
            do throws(IETF.RFC.`9110`.MediaRange.Error) {
                return try coder.parse(&input)
            } catch {
                return nil
            }
        }

        public func matches(_ pattern: String) -> Bool {
            guard let range = IETF.RFC.`9110`.MediaRange.parse(pattern) else {
                return false
            }
            return matches(range)
        }
    }
#endif
