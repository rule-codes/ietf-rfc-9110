#if Coder
    extension IETF.RFC.`9110`.Negotiation {

        public static func selectMediaType(
            from available: [IETF.RFC.`9110`.MediaType],
            acceptHeader: String?
        ) -> IETF.RFC.`9110`.MediaType? {
            guard let acceptHeader else { return selectMediaType(from: available, preferences: []) }
            let preferences = MediaTypePreference.parse(acceptHeader)
            guard !preferences.isEmpty else { return nil }
            return selectMediaType(from: available, preferences: preferences)
        }

        public static func selectMediaTypes(
            from available: [IETF.RFC.`9110`.MediaType],
            acceptHeader: String?
        ) -> [IETF.RFC.`9110`.MediaType] {
            guard let acceptHeader else { return selectMediaTypes(from: available, preferences: []) }
            let preferences = MediaTypePreference.parse(acceptHeader)
            guard !preferences.isEmpty else { return [] }
            return selectMediaTypes(from: available, preferences: preferences)
        }
    }
#endif
