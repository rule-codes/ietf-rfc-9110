extension IETF.RFC.`9110`.Negotiation.LanguagePreference {

    struct Index {

        private var nodes: [Node]

        private var wildcard: (quality: IETF.RFC.`9110`.Negotiation.QualityValue, position: Int)?

        private let count: Int

        init?(_ preferences: [IETF.RFC.`9110`.Negotiation.LanguagePreference], offers: Int) {
            guard Swift.min(preferences.count, offers) > 8 else { return nil }
            self.nodes = [Node()]
            self.count = preferences.count
            for (position, preference) in preferences.enumerated() {
                insert(preference, at: position)
            }
        }
    }
}

extension IETF.RFC.`9110`.Negotiation.LanguagePreference.Index {

    private struct Node {

        var children: [Substring: Int] = [:]

        var range: (quality: IETF.RFC.`9110`.Negotiation.QualityValue, position: Int)?

        var longer: (quality: IETF.RFC.`9110`.Negotiation.QualityValue, position: Int, length: Int)?
    }

    private static func subtags(of tag: String) -> [Substring] {
        tag.split(separator: "-", omittingEmptySubsequences: false)
    }

    private mutating func insert(_ preference: IETF.RFC.`9110`.Negotiation.LanguagePreference, at position: Int) {
        let range = preference.language.value.lowercased()
        guard range != "*" else {
            if wildcard == nil { wildcard = (preference.quality, count + position) }
            return
        }
        guard !range.isEmpty || wildcard == nil else { return }

        let length = range.utf8.count
        var node = 0
        for (depth, subtag) in Self.subtags(of: range).enumerated() {
            if depth > 0, preference.quality > .zero, nodes[node].longer.map({ preference.quality > $0.quality }) ?? true {
                nodes[node].longer = (preference.quality, position, length)
            }
            if let child = nodes[node].children[subtag] {
                node = child
            } else {
                nodes[node].children[subtag] = nodes.endIndex
                node = nodes.endIndex
                nodes.append(Node())
            }
        }
        if nodes[node].range == nil { nodes[node].range = (preference.quality, position) }
    }

    func match(for tag: String) -> (quality: IETF.RFC.`9110`.Negotiation.QualityValue, position: Int)? {
        var node = 0
        var best = wildcard
        for subtag in Self.subtags(of: tag.lowercased()) {
            guard let child = nodes[node].children[subtag] else { break }
            node = child
            if let range = nodes[node].range { best = range }
        }
        return best
    }

    func lookupMatch(for tag: String) -> (quality: IETF.RFC.`9110`.Negotiation.QualityValue, position: Int, truncation: Int)? {
        let direct = match(for: tag)
        if let direct, direct.position < count {
            return (direct.quality, direct.position, 0)
        }

        let tag = tag.lowercased()
        let subtags = Self.subtags(of: tag)
        var node: Int? = 0
        for subtag in subtags {
            node = node.flatMap { nodes[$0].children[subtag] }
        }
        if subtags.reversed().first.map({ $0.count > 1 }) == true, let longer = node.flatMap({ nodes[$0].longer }) {
            return (longer.quality, longer.position, longer.length - tag.utf8.count)
        }
        return direct.map { ($0.quality, $0.position, 0) }
    }
}
