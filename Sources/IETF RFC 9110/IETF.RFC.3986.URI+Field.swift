import IETF_RFC_3986

extension IETF.RFC.`3986`.URI {

    init?(field value: IETF.RFC.`9110`.Field.Value) {
        do throws(IETF.RFC.`3986`.Error) {
            try self.init(value.text)
        } catch {
            return nil
        }
    }
}
