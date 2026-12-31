extension IETF.RFC.`9110`.Message.Headers {

    struct Each {

        let name: IETF.RFC.`9110`.Field.Name

        var fields: Array<IETF.RFC.`9110`.Field>.Iterator
    }

    func each(_ name: IETF.RFC.`9110`.Field.Name) -> Each {
        Each(name: name, fields: fields.makeIterator())
    }
}

extension IETF.RFC.`9110`.Message.Headers.Each: Swift.Sequence, IteratorProtocol {

    mutating func next() -> IETF.RFC.`9110`.Field.Value? {
        while let field = fields.next() {
            if field.name == name { return field.value }
        }
        return nil
    }
}
