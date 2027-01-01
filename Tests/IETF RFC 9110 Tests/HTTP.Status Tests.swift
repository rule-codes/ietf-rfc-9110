import IETF_RFC_9110
import Testing

@Suite
struct `HTTP.Status Tests` {
    @Test(.tags(.`section 15.2`))
    func `Status classes follow the first digit`() {
        #expect(HTTP.Status.ok.isSuccessful)
        #expect(HTTP.Status.notFound.isClientError)
        #expect(HTTP.Status.serviceUnavailable.isServerError)
    }

    @Test
    func `Status identity is its code`() {
        #expect(HTTP.Status(200) == .ok)
        #expect(HTTP.Status.ok.description == "200")
    }
}

extension `HTTP.Status Tests` {
    @Test(
        .tags(
            .`section 15.2`,
            .`section 15.2.1`,
            .`section 15.2.2`,
            .`section 15.3`,
            .`section 15.3.1`,
            .`section 15.3.2`,
            .`section 15.3.3`,
            .`section 15.3.4`,
            .`section 15.3.5`,
            .`section 15.3.6`,
            .`section 15.3.7`,
            .`section 15.4.1`,
            .`section 15.4.2`,
            .`section 15.4.3`,
            .`section 15.4.4`,
            .`section 15.4.5`,
            .`section 15.4.6`,
            .`section 15.4.8`,
            .`section 15.4.9`,
            .`section 15.5`,
            .`section 15.5.1`,
            .`section 15.5.2`,
            .`section 15.5.3`,
            .`section 15.5.4`,
            .`section 15.5.5`,
            .`section 15.5.6`,
            .`section 15.5.7`,
            .`section 15.5.8`,
            .`section 15.5.9`,
            .`section 15.5.10`,
            .`section 15.5.11`,
            .`section 15.5.12`,
            .`section 15.5.13`,
            .`section 15.5.14`,
            .`section 15.5.15`,
            .`section 15.5.16`,
            .`section 15.5.17`,
            .`section 15.5.18`,
            .`section 15.5.20`,
            .`section 15.5.21`,
            .`section 15.5.22`,
            .`section 15.6`,
            .`section 15.6.1`,
            .`section 15.6.2`,
            .`section 15.6.3`,
            .`section 15.6.4`,
            .`section 15.6.5`,
            .`section 15.6.6`
        ),
        arguments: [
            (.`continue`, 100),
            (.switchingProtocols, 101),
            (.ok, 200),
            (.created, 201),
            (.accepted, 202),
            (.nonAuthoritativeInformation, 203),
            (.noContent, 204),
            (.resetContent, 205),
            (.partialContent, 206),
            (.multipleChoices, 300),
            (.movedPermanently, 301),
            (.found, 302),
            (.seeOther, 303),
            (.notModified, 304),
            (.useProxy, 305),
            (.temporaryRedirect, 307),
            (.permanentRedirect, 308),
            (.badRequest, 400),
            (.unauthorized, 401),
            (.paymentRequired, 402),
            (.forbidden, 403),
            (.notFound, 404),
            (.methodNotAllowed, 405),
            (.notAcceptable, 406),
            (.proxyAuthenticationRequired, 407),
            (.requestTimeout, 408),
            (.conflict, 409),
            (.gone, 410),
            (.lengthRequired, 411),
            (.preconditionFailed, 412),
            (.contentTooLarge, 413),
            (.uriTooLong, 414),
            (.unsupportedMediaType, 415),
            (.rangeNotSatisfiable, 416),
            (.expectationFailed, 417),
            (.misdirectedRequest, 421),
            (.unprocessableContent, 422),
            (.upgradeRequired, 426),
            (.internalServerError, 500),
            (.notImplemented, 501),
            (.badGateway, 502),
            (.serviceUnavailable, 503),
            (.gatewayTimeout, 504),
            (.httpVersionNotSupported, 505),
        ] as [(HTTP.Status, Int)]
    )
    func `each registered status carries its code and belongs to the class of its first digit`(_ status: HTTP.Status, _ code: Int) {
        #expect(status.code == code)
        #expect(status.isInformational == (code / 100 == 1))
        #expect(status.isSuccessful == (code / 100 == 2))
        #expect(status.isRedirection == (code / 100 == 3))
        #expect(status.isClientError == (code / 100 == 4))
        #expect(status.isServerError == (code / 100 == 5))
        #expect(status.isFinal == (code >= 200))
    }

    @Test
    func `statuses are ordered by code and equal codes hash alike`() {
        #expect(HTTP.Status.ok < .notFound)
        #expect(!(HTTP.Status.notFound < .ok))
        #expect(Set<HTTP.Status>([.ok, 200, .created]).count == 2)
    }
}

extension `HTTP.Status Tests` {
    @Test(arguments: [Int.min, 0, 99, 1000, Int.max])
    func `a status keeps any code it is given`(_ code: Int) {
        #expect(HTTP.Status(code).code == code)
    }

    @Test
    func `a code beyond what Int holds stays beyond every status`() {
        #expect(HTTP.Status(UInt64.max).code == Int.max)
    }
}
