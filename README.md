# ietf-rfc-9110

Use this package when you work with HTTP meaning that does not depend on the protocol version: methods, status codes, header fields, media types, content negotiation, entity tags and conditional requests.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main")`
- `.product(name: "IETF RFC 9110", package: "ietf-rfc-9110")`
- `.product(name: "IETF RFC 9110 Byteranges", package: "ietf-rfc-9110")`
- `.product(name: "IETF RFC 9110 Additional Status Codes", package: "ietf-rfc-9110")`

## Products

- `IETF RFC 9110` (library)
- `IETF RFC 9110 Byteranges` (library)
- `IETF RFC 9110 Additional Status Codes` (library)

## Traits

- `Byteranges`
- `Coder`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_9110

- `IETF.RFC.9110` (enum)
- `IETF.RFC.9110.Authentication` (enum)
- `IETF.RFC.9110.Authentication.Challenge` (struct)
- `IETF.RFC.9110.Authentication.Challenge.Coder` (struct)
- `IETF.RFC.9110.Authentication.Challenge.Coder.Failure` (typealias)
- `IETF.RFC.9110.Authentication.Challenge.Error` (enum)
- `IETF.RFC.9110.Authentication.Credentials` (struct)
- `IETF.RFC.9110.Authentication.Credentials.Coder` (struct)
- `IETF.RFC.9110.Authentication.Credentials.Coder.Failure` (typealias)
- `IETF.RFC.9110.Authentication.Credentials.Error` (enum)
- `IETF.RFC.9110.Authentication.Scheme` (struct)
- `IETF.RFC.9110.Field` (struct)
- `IETF.RFC.9110.Field.Error` (enum)
- `IETF.RFC.9110.Field.Name` (struct)
- `IETF.RFC.9110.Field.Name.Error` (enum)
- `IETF.RFC.9110.Field.Value` (struct)
- `IETF.RFC.9110.Field.Value.Delimiter` (enum)
- `IETF.RFC.9110.Field.Value.Delimiter.Coder` (struct)
- `IETF.RFC.9110.Field.Value.Delimiter.Coder.Failure` (typealias)
- `IETF.RFC.9110.Field.Value.Delimiter.Coder.Output` (typealias)
- `IETF.RFC.9110.Field.Value.Delimiter.Error` (enum)
- `IETF.RFC.9110.Field.Value.List` (struct)
- `IETF.RFC.9110.Field.Value.List.Error` (enum)
- `IETF.RFC.9110.Field.Value.List.Failure` (typealias)
- `IETF.RFC.9110.Field.Value.List.Output` (typealias)
- `IETF.RFC.9110.Host` (struct)
- `IETF.RFC.9110.Host.Error` (enum)
- `IETF.RFC.9110.MediaRange` (struct)
- `IETF.RFC.9110.MediaRange.Coder` (struct)
- `IETF.RFC.9110.MediaRange.Coder.Failure` (typealias)
- `IETF.RFC.9110.MediaRange.Error` (enum)
- `IETF.RFC.9110.MediaType` (typealias)
- `IETF.RFC.9110.Message` (enum)
- `IETF.RFC.9110.Message.Headers` (struct)
- `IETF.RFC.9110.Message.Headers.Index` (typealias)
- `IETF.RFC.9110.Message.Headers.Side` (enum)
- `IETF.RFC.9110.Message.Request` (struct)
- `IETF.RFC.9110.Message.Request.Checkpoint` (typealias)
- `IETF.RFC.9110.Message.Response` (struct)
- `IETF.RFC.9110.Message.Response.Checkpoint` (typealias)
- `IETF.RFC.9110.Message.Trailers` (struct)
- `IETF.RFC.9110.Message.Trailers.Index` (typealias)
- `IETF.RFC.9110.Method` (struct)
- `IETF.RFC.9110.Negotiation` (enum)
- `IETF.RFC.9110.Negotiation.CharsetPreference` (struct)
- `IETF.RFC.9110.Negotiation.CharsetPreference.Coder` (struct)
- `IETF.RFC.9110.Negotiation.CharsetPreference.Coder.Failure` (typealias)
- `IETF.RFC.9110.Negotiation.EncodingPreference` (struct)
- `IETF.RFC.9110.Negotiation.EncodingPreference.Coder` (struct)
- `IETF.RFC.9110.Negotiation.EncodingPreference.Coder.Failure` (typealias)
- `IETF.RFC.9110.Negotiation.LanguagePreference` (struct)
- `IETF.RFC.9110.Negotiation.LanguagePreference.Coder` (struct)
- `IETF.RFC.9110.Negotiation.LanguagePreference.Coder.Failure` (typealias)
- `IETF.RFC.9110.Negotiation.LanguageRange` (struct)
- `IETF.RFC.9110.Negotiation.LanguageRange.Error` (enum)
- `IETF.RFC.9110.Negotiation.MediaTypePreference` (struct)
- `IETF.RFC.9110.Negotiation.MediaTypePreference.Coder` (struct)
- `IETF.RFC.9110.Negotiation.MediaTypePreference.Coder.Failure` (typealias)
- `IETF.RFC.9110.Negotiation.MediaTypePreference.Coder.Output` (typealias)
- `IETF.RFC.9110.Negotiation.MediaTypePreference.Error` (enum)
- `IETF.RFC.9110.Negotiation.QualityValue` (struct)
- `IETF.RFC.9110.Negotiation.QualityValue.Coder` (struct)
- `IETF.RFC.9110.Negotiation.QualityValue.Coder.Failure` (typealias)
- `IETF.RFC.9110.Negotiation.QualityValue.Coder.Output` (typealias)
- `IETF.RFC.9110.Negotiation.QualityValue.Error` (enum)
- `IETF.RFC.9110.Negotiation.Vary` (struct)
- `IETF.RFC.9110.Negotiation.Weight` (enum)
- `IETF.RFC.9110.Negotiation.Weight.Coder` (struct)
- `IETF.RFC.9110.Negotiation.Weight.Coder.Failure` (typealias)
- `IETF.RFC.9110.Negotiation.Weight.Error` (enum)
- `IETF.RFC.9110.Negotiation.Weighted` (struct)
- `IETF.RFC.9110.Negotiation.Weighted.Error` (enum)
- `IETF.RFC.9110.Negotiation.Weighted.Failure` (typealias)
- `IETF.RFC.9110.Negotiation.Weighted.Output` (typealias)
- `IETF.RFC.9110.OWS` (enum)
- `IETF.RFC.9110.OWS.Coder` (struct)
- `IETF.RFC.9110.OWS.Coder.Failure` (typealias)
- `IETF.RFC.9110.OWS.Coder.Output` (typealias)
- `IETF.RFC.9110.Parameter` (struct)
- `IETF.RFC.9110.Parameter.Coder` (struct)
- `IETF.RFC.9110.Parameter.Coder.Failure` (typealias)
- `IETF.RFC.9110.Parameter.Error` (enum)
- `IETF.RFC.9110.Parameter.Prefixed` (struct)
- `IETF.RFC.9110.Parameter.Prefixed.Failure` (typealias)
- `IETF.RFC.9110.Parameter.Value` (struct)
- `IETF.RFC.9110.Parameter.Value.Failure` (typealias)
- `IETF.RFC.9110.Parameter.Value.Output` (typealias)
- `IETF.RFC.9110.Precondition` (enum)
- `IETF.RFC.9110.QuotedString` (enum)
- `IETF.RFC.9110.QuotedString.Coder` (struct)
- `IETF.RFC.9110.QuotedString.Coder.Failure` (typealias)
- `IETF.RFC.9110.QuotedString.Coder.Output` (typealias)
- `IETF.RFC.9110.QuotedString.Error` (enum)
- `IETF.RFC.9110.RWS` (enum)
- `IETF.RFC.9110.RWS.Coder` (struct)
- `IETF.RFC.9110.RWS.Coder.Failure` (typealias)
- `IETF.RFC.9110.RWS.Coder.Output` (typealias)
- `IETF.RFC.9110.RWS.Error` (enum)
- `IETF.RFC.9110.Representation` (enum)
- `IETF.RFC.9110.Representation.Encoding` (struct)
- `IETF.RFC.9110.Representation.Language` (struct)
- `IETF.RFC.9110.Representation.Validator` (enum)
- `IETF.RFC.9110.Representation.Validator.EntityTag` (struct)
- `IETF.RFC.9110.Representation.Validator.EntityTag.Coder` (struct)
- `IETF.RFC.9110.Representation.Validator.EntityTag.Coder.Failure` (typealias)
- `IETF.RFC.9110.Representation.Validator.EntityTag.Error` (enum)
- `IETF.RFC.9110.Status` (struct)
- `IETF.RFC.9110.Status.Reason` (struct)
- `IETF.RFC.9110.Target` (enum)
- `IETF.RFC.9110.Target.Error` (enum)
- `IETF.RFC.9110.Token` (struct)
- `IETF.RFC.9110.Token.Coder` (struct)
- `IETF.RFC.9110.Token.Coder.Failure` (typealias)
- `IETF.RFC.9110.Token.Coder.Output` (typealias)
- `IETF.RFC.9110.Token.Error` (enum)
- `IETF.RFC.9110.Version` (struct)
- `IETF.RFC.9110.Version.Error` (enum)

### IETF_RFC_9110_Additional_Status_Codes

- `IETF.RFC.6585` (enum)
- `IETF.RFC.7725` (enum)
- `IETF.RFC.8297` (enum)
- `IETF.RFC.8470` (enum)

## Left out

What RFC 9110 says and this package does not implement, with the reason.

- Message framing and connection management of HTTP/1.1, HTTP/2 and HTTP/3: they belong to `ietf-rfc-9112`, `ietf-rfc-9113` and the publication of RFC 9114.
- Caching: it belongs to `ietf-rfc-9111`. This package states only which statuses are heuristically cacheable.
- The syntax, normalization and comparison of URIs (section 4): it belongs to `ietf-rfc-3986`. That an `http` or `https` URI names a host and carries no user information is checked here.
- Verifying a server's certificate against an `https` origin (section 4.3): it belongs to the TLS implementation, and its rules to RFC 9525.
- The value of `From` (section 10.1.2) is a mailbox: it belongs to `ietf-rfc-5322`.
- Content codings themselves, such as gzip and deflate (section 8.4.1): they belong to the publications that define each format.
- Language tags (section 8.5.1): they belong to RFC 5646.
- Particular authentication schemes (section 11): each belongs to the document that defines it.
- What a server, client, proxy or cache must do with a message beyond the meaning this package states: routing and rejecting misdirected requests (section 7), transforming content (section 7.7), and the behaviour each method and status asks of its parties (sections 9 and 15). It is behaviour of an implementation.
- Registering new methods, statuses, fields and codings, and the IANA registries (sections 16 and 18): it is advice to authors of specifications that code cannot carry out.
- Security and privacy considerations (section 17): advice that code cannot carry out. The limit that bears on parsing is kept: a comment nested deeper than 32 levels is refused.
- Octets that are not UTF-8 in quoted strings, comments and entity tags (sections 5.6.4, 5.6.5 and 8.8.3): not done yet, [Issues#359](https://github.com/rule-codes/Issues/issues/359).
- Refusing control characters other than CR, LF and NUL in a field value that is sent (section 5.5): not done yet, [Issues#360](https://github.com/rule-codes/Issues/issues/360).
- The header fields of combined partial responses (section 15.3.7.3): not done yet, [Issues#361](https://github.com/rule-codes/Issues/issues/361).
