import Cardinal
import IETF_RFC_9110
import Testing

private typealias Ranges = IETF.RFC.`9110`.Range

private func read(_ text: String) -> Ranges? {
    Ranges(IETF.RFC.`9110`.Field.Value(unchecked: text))
}

private func positions(_ text: String, length: Cardinal = 10000) -> [ClosedRange<Cardinal>]? {
    read(text).map { range in range.specs.compactMap { $0.positions(length: length) } }
}

private func contentRange(_ text: String) -> Ranges.Content? {
    Ranges.Content(IETF.RFC.`9110`.Field.Value(unchecked: text))
}

private func answer(_ text: String, length: Cardinal = 10000, policy: Ranges.Policy = .init()) -> Ranges.Answer? {
    read(text).map { $0.answer(method: .get, length: length, policy: policy) }
}

@Suite struct `HTTP.Range Tests` {

    @Test(.tags(.`section 14.1`, .`rule range-unit`)) func `14.1 a range unit is compared without case, and none is reserved`() {
        #expect(Ranges.Unit("BYTES") == .bytes)
        #expect(Set([Ranges.Unit.bytes, Ranges.Unit("BYTES")]) == [.bytes])
        #expect(Ranges.Unit("None") == Ranges.Unit.none)
        #expect(Ranges.Unit("by tes") == nil)
        #expect(Ranges.Unit("") == nil)
        #expect(Ranges(unit: .none, specs: [.suffix(length: 1)]) == nil)
    }

    @Test(
        .tags(
            .`section 14`,
            .`section 14.1.1`,
            .`section 14.2`,
            .`rule Range`,
            .`rule first-pos`,
            .`rule int-range`,
            .`rule last-pos`,
            .`rule other-range`,
            .`rule range-set`,
            .`rule range-spec`,
            .`rule ranges-specifier`,
            .`rule suffix-length`,
            .`rule suffix-range`
        )
    ) func `14.1.1 the three forms of a range-spec are read and written`() throws {
        let range = try #require(read("bytes=0-499,500-,-500"))
        #expect(range.specs.count == 3)
        #expect(IETF.RFC.`9110`.Field.Value(range: range).text == "bytes=0-499,500-,-500")
        let other = try #require(read("exampleunit=1.2-4.3"))
        let spec = try #require(Ranges.Spec.Other("1.2-4.3"))
        #expect(other.specs == [.other(spec)])
        #expect(IETF.RFC.`9110`.Field.Value(range: other).text == "exampleunit=1.2-4.3")
    }

    @Test(
        .tags(
            .`section 14.1.1`,
            .`rule first-pos`,
            .`rule int-range`,
            .`rule last-pos`,
            .`rule other-range`,
            .`rule range-set`,
            .`rule range-spec`,
            .`rule ranges-specifier`,
            .`rule suffix-length`,
            .`rule suffix-range`
        ),
        arguments: [
            "bytes=500-499", "bytes=10000000000000000000000000000001-10000000000000000000000000000000",
            "bytes=a", "bytes=", "bytes=,", "bytes 0-1", "=0-1", "bytes=0 -1",
        ]
    )
    func `14.1.1 an invalid ranges-specifier is not read`(_ text: String) {
        #expect(read(text) == nil)
    }

    @Test func `verified erratum 7306 optional white space follows the equals sign`() {
        #expect(positions("bytes= 0-999, 4500-5499, -1000") == [0...999, 4500...5499, 9000...9999])
    }

    @Test(.tags(.`section 14.1.2`)) func `14.1.2 the byte range examples for length 10000`() {
        #expect(positions("bytes=0-499") == [0...499])
        #expect(positions("bytes=500-999") == [500...999])
        #expect(positions("bytes=-500") == [9500...9999])
        #expect(positions("bytes=9500-") == [9500...9999])
        #expect(positions("bytes=0-0,-1") == [0...0, 9999...9999])
        #expect(positions("bytes=500-600,601-999") == [500...600, 601...999])
        #expect(positions("bytes=500-700,601-999") == [500...700, 601...999])
    }

    @Test(.tags(.`section 2.3`, .`section 14.1.2`)) func `14.1.2 what is beyond the end, empty or very large`() {
        #expect(positions("bytes=9000-20000") == [9000...9999])
        #expect(positions("bytes=-20000") == [0...9999])
        #expect(positions("bytes=10000-") == [])
        #expect(positions("bytes=-0") == [])
        #expect(positions("bytes=0-99999999999999999999999999") == [0...9999])
        #expect(positions("bytes=99999999999999999999999999-") == [])
        #expect(positions("bytes=-99999999999999999999999999") == [0...9999])
        #expect(positions("bytes=0-,-1", length: 0) == [])
    }

    @Test(.tags(.`section 14`, .`section 14.1.2`, .`section 14.2`, .`section 15.3.7.2`, .`rule Range`)) func `14.2 a satisfiable set is sent as parts, in the order asked`() throws {
        let second = try #require(Ranges.Content(positions: 7000...7999, completeLength: 8000))
        let first = try #require(Ranges.Content(positions: 500...999, completeLength: 8000))
        #expect(answer("bytes=7000-7999,500-999", length: 8000) == .partial([second, first]))
    }

    @Test(.tags(.`section 14`, .`section 14.2`, .`rule Range`)) func `14.2 the field is ignored for another method, unit or an empty representation`() throws {
        let range = try #require(read("bytes=0-1"))
        #expect(range.answer(method: .head, length: 10, policy: .init()) == .ignore)
        #expect(answer("exampleunit=1-2") == .ignore)
        #expect(answer("bytes=-1", length: 0) == .ignore)
    }

    @Test(.tags(.`section 14`, .`section 14.2`, .`section 15.5.17`, .`rule Range`)) func `15.5.17 an unsatisfiable set is answered with 416`() {
        #expect(answer("bytes=47022-", length: 47022) == .unsatisfiable(.init(unsatisfied: 47022)))
        #expect(answer("bytes=0-", length: 0) == .unsatisfiable(.init(unsatisfied: 0)))
    }

    @Test(.tags(.`section 17.15`)) func `17.15 overlapping and small unordered ranges follow the caller's policy`() {
        #expect(answer("bytes=0-,0-,0-") == .ignore)
        #expect(answer("bytes=0-,0-,0-", policy: .init(excess: .refuse)) == .unsatisfiable(.init(unsatisfied: 10000)))
        #expect(answer("bytes=900-900,500-500,100-100") == .ignore)
        #expect(answer("bytes=100-100,500-500,900-900") != .ignore)
        #expect(answer("bytes=500-700,601-999") != .ignore)
        #expect(answer("bytes=0-,0-,0-", policy: .init(overlapping: 3)) != .ignore)
    }

    @Test(.tags(.`section 14.3`, .`rule Accept-Ranges`, .`rule acceptable-ranges`)) func `14.3 Accept-Ranges is read and written`() {
        #expect(IETF.RFC.`9110`.Field.Name.acceptRanges.rawValue == "Accept-Ranges")
        #expect(IETF.RFC.`9110`.Field.Value(acceptRanges: .bytes).text == "bytes")
        #expect(IETF.RFC.`9110`.Field.Value(acceptRanges: .none).text == "none")
        #expect(Ranges.Accept(IETF.RFC.`9110`.Field.Value(unchecked: "Bytes")) == .bytes)
        #expect(Ranges.Accept(IETF.RFC.`9110`.Field.Value(unchecked: "")) == nil)
    }

    @Test(
        .tags(.`section 14.4`, .`section 15.3.7.1`, .`rule Content-Range`, .`rule complete-length`, .`rule incl-range`, .`rule range-resp`, .`rule unsatisfied-range`),
        arguments: [
            "bytes 42-1233/1234", "bytes 42-1233/*", "bytes */1234", "bytes 0-499/1234", "bytes 500-999/1234",
            "bytes 500-1233/1234", "bytes 734-1233/1234",
        ]
    )
    func `14.4 the Content-Range examples are read and written`(_ text: String) throws {
        let range = try #require(contentRange(text))
        #expect(IETF.RFC.`9110`.Field.Value(contentRange: range).text == text)
    }

    @Test(
        .tags(.`section 14.4`, .`section 15.3.7.1`, .`rule Content-Range`, .`rule complete-length`, .`rule incl-range`, .`rule range-resp`, .`rule unsatisfied-range`),
        arguments: [
            "bytes 500-499/1234", "bytes 0-1234/1234", "bytes */*", "bytes 0-1", "bytes0-1/2", "bytes a-1/2",
            "bytes 0-99999999999999999999999999/*",
        ]
    )
    func `14.4 an invalid Content-Range is not read`(_ text: String) {
        #expect(contentRange(text) == nil)
    }
}

extension `HTTP.Range Tests` {
    @Test func `14.1.1 white space around a range-spec and an empty member are left out`() {
        #expect(positions("bytes=0-1 \t, ,2-3") == [0...1, 2...3])
        #expect(read("bytes=0-x") == nil)
    }

    @Test(
        .tags(
            .`section 14.1.1`,
            .`rule first-pos`,
            .`rule int-range`,
            .`rule last-pos`,
            .`rule other-range`,
            .`rule range-set`,
            .`rule range-spec`,
            .`rule ranges-specifier`,
            .`rule suffix-length`,
            .`rule suffix-range`
        )
    ) func `14.1.1 a range-spec of another unit asks no positions`() throws {
        let spec = Ranges.Spec.other(try #require(Ranges.Spec.Other("1-x")))
        #expect(read("exampleunit=1-x")?.specs == [spec])
        #expect(!spec.isSatisfiable(length: 10))
        #expect(spec.positions(length: 10) == nil)
        #expect(Ranges.Spec.Other("") == nil)
        #expect(Ranges.Spec.Other("a b") == nil)
    }

    @Test(
        .tags(
            .`section 14.1.1`,
            .`rule first-pos`,
            .`rule int-range`,
            .`rule last-pos`,
            .`rule other-range`,
            .`rule range-set`,
            .`rule range-spec`,
            .`rule ranges-specifier`,
            .`rule suffix-length`,
            .`rule suffix-range`
        )
    ) func `14.1.1 a range that ends before it starts is no range`() {
        #expect(Ranges.Spec.IntRange(first: 1, last: 0) == nil)
        #expect(Ranges.Spec.IntRange(first: 1, last: 1)?.last == 1)
    }

    @Test(.tags(.`section 14.3`, .`rule Accept-Ranges`, .`rule acceptable-ranges`)) func `14.3 an empty member of Accept-Ranges is left out and a member that is no unit refused`() {
        #expect(Ranges.Accept(IETF.RFC.`9110`.Field.Value(unchecked: "bytes, ,")) == .bytes)
        #expect(Ranges.Accept(IETF.RFC.`9110`.Field.Value(unchecked: "by tes")) == nil)
        #expect(Ranges.Accept(IETF.RFC.`9110`.Field.Value(unchecked: "")) == nil)
    }

    @Test(arguments: ["bytes 0-1", "bytes */*", "bytes 0/2", "bytes 1-0/2", "bytes 0-2/2", "bytes x-1/2", "0-1/2", "b@ 0-1/2"])
    func `14.4 a Content-Range without its parts is not read`(_ text: String) {
        #expect(contentRange(text) == nil)
    }
}

extension `HTTP.Range Tests` {
    @Test func `14.4 a Content-Range of one byte is read, and a length that is no number refused`() {
        #expect(contentRange("bytes 5-5/10")?.positions == 5...5)
        #expect(contentRange("bytes 0-1/x") == nil)
    }
}
