extension IETF.RFC.`9110`.Message.Headers {

    public func forwarded() -> Self {
        var dropped = connectionOptions
        dropped.formUnion([.connection, .proxyConnection, .keepAlive, .te, .transferEncoding, .upgrade])
        return Self(filter { !dropped.contains($0.name) })
    }

    var connectionOptions: Set<IETF.RFC.`9110`.Field.Name> {
        var options: Set<IETF.RFC.`9110`.Field.Name> = []
        for value in self[.connection] {
            for element in value.text.split(separator: ",") {
                let option = element.drop(while: { $0 == " " || $0 == "\t" }).prefix(while: { $0 != " " && $0 != "\t" })
                guard !option.isEmpty else { continue }
                options.insert(IETF.RFC.`9110`.Field.Name(unchecked: String(option)))
            }
        }
        return options
    }
}
