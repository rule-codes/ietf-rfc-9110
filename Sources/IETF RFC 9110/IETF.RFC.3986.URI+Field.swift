import IETF_RFC_3986

extension IETF.RFC.`3986`.URI {

    init?(field value: IETF.RFC.`9110`.Field.Value) {
        do throws(IETF.RFC.`3986`.Error) {
            try self.init(value.text)
        } catch {
            return nil
        }
    }

    var isUsableInHTTP: Bool {
        guard isHTTP || isRelative else { return true }
        guard userinfo == nil, host != .registeredName("") else { return false }
        return isRelative || host != nil
    }

    var withoutUserinfo: IETF.RFC.`3986`.URI {
        guard userinfo != nil else { return self }
        return IETF.RFC.`3986`.URI(unchecked: "\(value.prefix { $0 != "/" })//\(value.drop { $0 != "@" }.dropFirst())")
    }
}
