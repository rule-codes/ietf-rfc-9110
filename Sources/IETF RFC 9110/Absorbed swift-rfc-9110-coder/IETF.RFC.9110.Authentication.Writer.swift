#if Coder
    import Byte

    extension IETF.RFC.`9110`.Authentication {

        enum Writer {}
    }

    extension IETF.RFC.`9110`.Authentication.Writer {

        static func check(_ token: String) throws(IETF.RFC.`9110`.Authentication.Error) {
            do throws(IETF.RFC.`9110`.Token.Error) {
                _ = try IETF.RFC.`9110`.Token(token)
            } catch {
                throw .unwritable(error)
            }
        }

        static func check(
            _ scheme: IETF.RFC.`9110`.Authentication.Scheme,
            _ payload: IETF.RFC.`9110`.Authentication.Payload
        ) throws(IETF.RFC.`9110`.Authentication.Error) {
            try check(scheme.name)
            try check(payload.parameters)
        }

        static func check(_ parameters: IETF.RFC.`9110`.Authentication.Parameters) throws(IETF.RFC.`9110`.Authentication.Error) {
            for parameter in parameters.elements {
                try check(parameter.name.description)
            }
        }

        static func write<Buffer: RangeReplaceableCollection<Byte>>(_ text: String, into buffer: inout Buffer) {
            buffer.append(contentsOf: text.utf8.lazy.map(Byte.init(bitPattern:)))
        }
    }
#endif
