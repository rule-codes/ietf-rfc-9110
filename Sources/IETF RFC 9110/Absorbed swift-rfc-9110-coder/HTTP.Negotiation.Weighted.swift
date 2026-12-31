#if Coder
    public import Byte
    public import Coder
    public import Cursor

    extension IETF.RFC.`9110`.Negotiation {

        @frozen public struct Weighted<Value: Coding>: Coding
        where
            Value.Input: Cursor.`Protocol`<Byte, Never> & Copyable & Escapable,
            Value.Buffer: RangeReplaceableCollection<Byte>,
            Value.Output: Copyable & Escapable
        {

            public let value: Value

            public init(_ value: Value) {
                self.value = value
            }
        }
    }

    extension IETF.RFC.`9110`.Negotiation.Weighted {

        public typealias Output = (
            value: Value.Output,
            quality: IETF.RFC.`9110`.Negotiation.QualityValue
        )

        public typealias Failure = IETF.RFC.`9110`.Negotiation.Weighted<Value>.Error

        public borrowing func parse(_ input: inout Value.Input) throws(Failure) -> Output {
            let parsed: Value.Output
            do throws(Value.Failure) {
                parsed = try value.parse(&input)
            } catch {
                throw .value(error)
            }

            let mark = input.checkpoint
            IETF.RFC.`9110`.OWS.Coder<Input, Buffer>().parse(&input)
            guard let semicolon = input.next(), semicolon.bitPattern == 0x3B else {
                input.seek(to: mark)
                return (value: parsed, quality: .default)
            }
            input.seek(to: mark)

            do throws(IETF.RFC.`9110`.Negotiation.Weight.Error) {
                let quality = try IETF.RFC.`9110`.Negotiation.Weight.Coder<Input, Buffer>().parse(&input)
                return (value: parsed, quality: quality)
            } catch {
                input.seek(to: mark)
                throw .weight(error)
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Value.Buffer) throws(Failure) {
            do throws(Value.Failure) {
                try value.serialize(output.value, into: &buffer)
            } catch {
                throw .value(error)
            }

            guard output.quality != .default else { return }
            buffer.append(contentsOf: ";q=\(output.quality)".utf8.lazy.map(Byte.init(bitPattern:)))
        }
    }

    extension IETF.RFC.`9110`.Negotiation.Weighted: Swift.Sendable where Value: Swift.Sendable {}
    extension IETF.RFC.`9110`.Negotiation.Weighted: Swift.Equatable where Value: Swift.Equatable {}
    extension IETF.RFC.`9110`.Negotiation.Weighted: Swift.Hashable where Value: Swift.Hashable {}
#endif
