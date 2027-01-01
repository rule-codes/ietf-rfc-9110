import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Product.Identifiers Tests` {
    @Test(
        .tags(.`section 10.1.5`, .`section 10.2.4`, .`rule Server`, .`rule User-Agent`, .`rule product`, .`rule product-version`),
        arguments: ["CERN-LineMode/2.15 libwww/2.17b3", "CERN/3.0 libwww/2.17", "curl/8.0 (x; (y)) zlib"]
    )
    func `the products of User-Agent and Server are read and written`(_ text: String) throws {
        let identifiers = try #require(HTTP.Product.Identifiers(HTTP.Field.Value(unchecked: text)))
        #expect(HTTP.Field.Value(products: identifiers).text == text)
    }

    @Test(.tags(.`section 10.1.5`, .`section 10.2.4`, .`rule Server`, .`rule User-Agent`, .`rule product`, .`rule product-version`), arguments: ["", "(comment first)", "a/ b", "a(b)"])
    func `a value outside the grammar is refused`(_ text: String) {
        #expect(HTTP.Product.Identifiers(HTTP.Field.Value(unchecked: text)) == nil)
    }
}

extension `HTTP.Product.Identifiers Tests` {
    @Test(.tags(.`section 10.1.5`, .`section 10.2.4`, .`rule Server`, .`rule User-Agent`, .`rule product`, .`rule product-version`), arguments: ["a (b", "a @", "a b/"])
    func `an open comment or what is no product after the first is refused`(_ text: String) {
        #expect(HTTP.Product.Identifiers(HTTP.Field.Value(unchecked: text)) == nil)
    }

    @Test
    func `white space around the products is left out`() {
        #expect(HTTP.Product.Identifiers(HTTP.Field.Value(unchecked: " a/1  b\t"))?.description == "a/1 b")
    }

    @Test
    func `each product and comment after the first is written as text`() throws {
        let identifiers = try #require(HTTP.Product.Identifiers(HTTP.Field.Value(unchecked: "curl/8.0 (x) zlib")))
        #expect(identifiers.rest.map(\.description) == ["(x)", "zlib"])
    }
}
