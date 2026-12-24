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
