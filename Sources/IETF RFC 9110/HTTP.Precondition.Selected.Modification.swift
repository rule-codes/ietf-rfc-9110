public import IETF_RFC_5322

extension IETF.RFC.`9110`.Precondition.Selected {

    @frozen public struct Modification: Equatable, Hashable {
        public var moment: IETF.RFC.`5322`.DateTime

        public var now: IETF.RFC.`5322`.DateTime

        public var strength: IETF.RFC.`9110`.Representation.Validator.Strength

        public init(
            moment: IETF.RFC.`5322`.DateTime,
            now: IETF.RFC.`5322`.DateTime,
            strength: IETF.RFC.`9110`.Representation.Validator.Strength = .weak
        ) {
            self.moment = moment
            self.now = now
            self.strength = strength
        }
    }
}
