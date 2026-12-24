public import Cardinal
public import IETF_RFC_5322

extension IETF.RFC.`9110` {
    @frozen public enum Retry: Equatable, Hashable, Sendable {
        case delay(Cardinal)
        case date(IETF.RFC.`5322`.DateTime)
    }
}

extension IETF.RFC.`9110`.Retry {
    public init?(_ value: IETF.RFC.`9110`.Field.Value, now: IETF.RFC.`5322`.DateTime) {
        self.init(value, reference: now)
    }

    private init?(_ value: IETF.RFC.`9110`.Field.Value, reference: IETF.RFC.`5322`.DateTime?) {
        var text = Substring(value.text)
        while let first = text.first, first == " " || first == "\t" { text.removeFirst() }
        while let last = text.last, last == " " || last == "\t" { text.removeLast() }
        guard !text.isEmpty, text.utf8.allSatisfy({ (0x30...0x39).contains($0) }) else {
            guard let date = value.dateTime(reference: reference) else { return nil }
            self = .date(date)
            return
        }
        self = .delay(Cardinal(String(text)) ?? .max)
    }

    public func wait(from now: IETF.RFC.`5322`.DateTime) -> Swift.Duration {
        switch self {
        case .delay(let seconds):
            return .seconds(Int64(Int(clamping: seconds)))

        case .date(let date):
            let (seconds, overflow) = Int64(date.secondsSinceEpoch).subtractingReportingOverflow(Int64(now.secondsSinceEpoch))
            guard !overflow else { return date > now ? .seconds(Int64.max) : .zero }
            return .seconds(max(seconds, 0))
        }
    }

    public static func wait(
        in headers: IETF.RFC.`9110`.Message.Headers,
        now: IETF.RFC.`5322`.DateTime? = nil
    ) -> Swift.Duration? {
        let sent = headers[.date].first?.dateTime(reference: now)
        guard let value = headers[.retryAfter].first, let retry = Self(value, reference: now ?? sent) else { return nil }
        switch retry {
        case .delay(let seconds): return .seconds(Int64(Int(clamping: seconds)))

        case .date:
            guard let sent else { return nil }
            return retry.wait(from: sent)
        }
    }
}

extension IETF.RFC.`9110`.Field.Value {
    public init(retry: IETF.RFC.`9110`.Retry) {
        switch retry {
        case .delay(let seconds): self.init(unchecked: "\(seconds)")
        case .date(let date): self.init(dateTime: date)
        }
    }
}
