extension IETF.RFC.`9110`.Message.Trailers {

    public func forwarded(with headers: IETF.RFC.`9110`.Message.Headers) -> Self {
        let dropped = headers.connectionOptions
        return Self(filter { !dropped.contains($0.name) })
    }
}
