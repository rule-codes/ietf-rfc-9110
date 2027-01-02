public import IETF_RFC_5322

extension IETF.RFC.`9110` {

    public struct Date: Sendable, Hashable {

        public let moment: IETF.RFC.`5322`.DateTime

        public init(_ moment: IETF.RFC.`5322`.DateTime) throws(Error) {
            let moment = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: moment.secondsSinceEpoch)
            guard (0...9999).contains(moment.components.year) else { throw .year }
            self.moment = moment
        }
    }
}

extension IETF.RFC.`9110`.Date {

    public init(_ text: String, now: IETF.RFC.`5322`.DateTime? = nil) throws(Error) {
        guard let moment = parseHTTPDate(text, now: now) else { throw .text }
        try self.init(moment)
    }
}

extension IETF.RFC.`9110`.Date: Comparable {

    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.moment < rhs.moment }
}

extension IETF.RFC.`9110`.Date: CustomStringConvertible {

    public var description: String { imfFixdate(moment) }
}
