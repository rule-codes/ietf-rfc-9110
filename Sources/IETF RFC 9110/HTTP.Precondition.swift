public import IETF_RFC_5322

extension IETF.RFC.`9110` {

    @frozen public enum Precondition: Equatable {

        case ifMatch(Tags)

        case ifNoneMatch(Tags)

        case ifModifiedSince(IETF.RFC.`5322`.DateTime)

        case ifUnmodifiedSince(IETF.RFC.`5322`.DateTime)

        case ifRange(IETF.RFC.`9110`.Representation.Validator)
    }
}

extension IETF.RFC.`9110`.Precondition {

    public var headerName: String {
        switch self {
        case .ifMatch:
            return "If-Match"

        case .ifNoneMatch:
            return "If-None-Match"

        case .ifModifiedSince:
            return "If-Modified-Since"

        case .ifUnmodifiedSince:
            return "If-Unmodified-Since"

        case .ifRange:
            return "If-Range"
        }
    }
}

extension IETF.RFC.`9110`.Precondition {

    public func evaluate(against selected: Selected?) -> Bool {
        switch self {
        case .ifMatch(let tags):
            guard let selected else { return false }
            switch tags {
            case .any:
                return true

            case .listed(let etags):
                guard let current = selected.entityTag else { return false }
                return etags.contains { IETF.RFC.`9110`.Representation.Validator.EntityTag.strongCompare($0, current) }
            }

        case .ifNoneMatch(let tags):
            guard let selected else { return true }
            switch tags {
            case .any:
                return false

            case .listed(let etags):
                guard let current = selected.entityTag else { return true }
                return !etags.contains { IETF.RFC.`9110`.Representation.Validator.EntityTag.weakCompare($0, current) }
            }

        case .ifModifiedSince(let date):
            guard let modification = selected?.modification else { return true }
            return modification.moment > date

        case .ifUnmodifiedSince(let date):
            guard let modification = selected?.modification else { return true }
            return modification.moment <= date

        case .ifRange(.entityTag(let etag)):
            guard let current = selected?.entityTag else { return false }
            return IETF.RFC.`9110`.Representation.Validator.EntityTag.strongCompare(etag, current)

        case .ifRange(.lastModified(let date)):
            guard let modification = selected?.modification, modification.strength == .strong else { return false }
            return modification.moment == date
        }
    }
}

extension IETF.RFC.`9110`.Precondition {

    public static func evaluate(
        _ preconditions: [Self],
        for method: IETF.RFC.`9110`.Method,
        extent: Extent,
        against selected: Selected?
    ) -> Outcome {
        guard method != .connect, method != .options, method != .trace else { return .proceed }

        var match: Self?
        var noneMatch: Self?
        var modifiedSince: Self?
        var unmodifiedSince: Self?
        var range: Self?
        for precondition in preconditions {
            switch precondition {
            case .ifMatch: match = precondition
            case .ifNoneMatch: noneMatch = precondition
            case .ifModifiedSince: modifiedSince = precondition
            case .ifUnmodifiedSince: unmodifiedSince = precondition
            case .ifRange: range = precondition
            }
        }

        if let guarding = match ?? unmodifiedSince, !guarding.evaluate(against: selected) {
            return .failed
        }

        let isRetrieval = method == .get || method == .head
        if let noneMatch {
            if !noneMatch.evaluate(against: selected) {
                return isRetrieval ? .notModified : .failed
            }
        } else if isRetrieval, let modifiedSince, !modifiedSince.evaluate(against: selected) {
            return .notModified
        }

        if method == .get, extent == .ranges, let range, !range.evaluate(against: selected) {
            return .ignoringRange
        }
        return .proceed
    }
}

extension IETF.RFC.`9110`.Precondition: Swift.Hashable {}
