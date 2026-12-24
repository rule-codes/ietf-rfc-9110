#if Coder
    import IETF_RFC_5322

    extension IETF.RFC.`9110`.Precondition {

        public static func evaluate<Content>(
            _ request: IETF.RFC.`9110`.Message.Request<Content>,
            against selected: Selected?
        ) -> Outcome {
            let headers = request.headers
            let now = selected?.modification?.now
            var preconditions: [Self] = []

            if let listed = joined(headers[.ifMatch]) {
                preconditions.append(parseIfMatch(listed) ?? .ifMatch(.listed([])))
            }
            if let listed = joined(headers[.ifNoneMatch]), let condition = parseIfNoneMatch(listed) {
                preconditions.append(condition)
            }
            if let now {
                if let value = single(headers[.ifModifiedSince]), let condition = parseIfModifiedSince(value, now: now) {
                    preconditions.append(condition)
                }
                if let value = single(headers[.ifUnmodifiedSince]), let condition = parseIfUnmodifiedSince(value, now: now) {
                    preconditions.append(condition)
                }
            }

            let extent: Extent = headers[.range].isEmpty ? .whole : .ranges
            let validator = single(headers[.ifRange]).flatMap { ifRange($0, reference: now) }
            if let validator {
                preconditions.append(validator)
            }

            let outcome = evaluate(preconditions, for: request.method, extent: extent, against: selected)
            guard outcome == .proceed, request.method == .get, extent == .ranges, validator == nil else { return outcome }
            return headers[.ifRange].isEmpty ? .proceed : .ignoringRange
        }

        private static func joined(_ values: [IETF.RFC.`9110`.Field.Value]) -> String? {
            values.isEmpty ? nil : values.map(\.text).joined(separator: ", ")
        }

        private static func single(_ values: [IETF.RFC.`9110`.Field.Value]) -> String? {
            values.count == 1 ? values[0].text : nil
        }
    }
#endif
