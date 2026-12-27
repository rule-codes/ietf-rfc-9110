public import IETF_RFC_3986

extension IETF.RFC.`9110` {
    @frozen public enum Target: Equatable, Hashable {
        case origin(path: IETF.RFC.`3986`.URI.Path, query: IETF.RFC.`3986`.URI.Query?)
        case resource(IETF.RFC.`3986`.URI)
        case authority(IETF.RFC.`3986`.URI.Authority)
        case asterisk
    }
}

extension IETF.RFC.`9110`.Target {

    public init(unchecked resource: String) {
        guard resource.utf8.first == UInt8(ascii: "/") else {
            self = .resource(IETF.RFC.`3986`.URI(unchecked: resource))
            return
        }
        let head = resource.utf8.prefix { $0 != UInt8(ascii: "?") }
        do {
            let path = try IETF.RFC.`3986`.URI.Path(Substring(head))
            let rest = resource.utf8.dropFirst(head.count)
            let query = rest.isEmpty ? nil : try IETF.RFC.`3986`.URI.Query(Substring(rest.dropFirst()))
            self = .origin(path: path, query: query)
        } catch {
            self = .resource(IETF.RFC.`3986`.URI(unchecked: resource))
        }
    }
}

extension IETF.RFC.`9110`.Target {

    public init(_ text: some StringProtocol) throws(Error) {
        let text = String(text)
        guard !text.isEmpty else { throw .empty }
        guard text != "*" else {
            self = .asterisk
            return
        }
        guard text.utf8.first == UInt8(ascii: "/") else {
            let resource: IETF.RFC.`3986`.URI
            do throws(IETF.RFC.`3986`.Error) {
                resource = try IETF.RFC.`3986`.URI(text)
            } catch {
                throw .resource(error)
            }
            guard !resource.isRelative else { throw .relative(text) }
            guard resource.isUsableInHTTP else { throw .resource(.invalidURI(text)) }
            self = .resource(resource)
            return
        }
        let head = text.utf8.prefix { $0 != UInt8(ascii: "?") }
        let path: IETF.RFC.`3986`.URI.Path
        do throws(IETF.RFC.`3986`.URI.Path.Error) {
            path = try IETF.RFC.`3986`.URI.Path(Substring(head))
        } catch {
            throw .path(error)
        }
        let rest = text.utf8.dropFirst(head.count)
        guard !rest.isEmpty else {
            self = .origin(path: path, query: nil)
            return
        }
        do throws(IETF.RFC.`3986`.URI.Query.Error) {
            self = .origin(path: path, query: try IETF.RFC.`3986`.URI.Query(Substring(rest.dropFirst())))
        } catch {
            throw .query(error)
        }
    }
}

extension IETF.RFC.`9110`.Target {
    public var path: IETF.RFC.`3986`.URI.Path? {
        switch self {
        case .origin(let path, _):
            return path

        case .resource(let resource):
            return resource.path == .empty ? nil : resource.path

        case .authority, .asterisk:
            return nil
        }
    }
}

extension IETF.RFC.`9110`.Target {
    public var query: IETF.RFC.`3986`.URI.Query? {
        switch self {
        case .origin(_, let query):
            return query

        case .resource(let resource):
            return resource.query

        case .authority, .asterisk:
            return nil
        }
    }
}

extension IETF.RFC.`9110`.Target {
    public var reference: String? {
        switch self {
        case .origin(let path, let query):
            return query.map { "\(path)?\($0)" } ?? path.description

        case .resource(let resource):
            return resource.value

        case .authority, .asterisk:
            return nil
        }
    }
}
