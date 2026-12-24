extension IETF.RFC.`9110`.Status {

    public var isValid: Bool {
        (100...599).contains(code)
    }

    public func equivalent(recognizing recognized: Set<Self> = []) -> Self {
        guard isValid else { return .internalServerError }
        guard !recognized.contains(self), IETF.RFC.`9110`.Status.Reason.phrase(code) == nil else { return self }
        return Self(code / 100 * 100)
    }

    public var isHeuristicallyCacheable: Bool {
        switch code {
        case 200, 203, 204, 206, 300, 301, 308, 404, 405, 410, 414, 501: true
        default: false
        }
    }
}
