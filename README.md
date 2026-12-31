# ietf-rfc-9110

An independent implementation of IETF RFC 9110. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you work with HTTP meaning that does not depend on the protocol version: methods, status codes, header fields, media types, content negotiation, entity tags and conditional requests.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main")`
- `.product(name: "IETF RFC 9110", package: "ietf-rfc-9110")`
- `.product(name: "IETF RFC 9110 Byteranges", package: "ietf-rfc-9110")`, which needs `traits: ["Byteranges"]` on the `.package` line
- `.product(name: "IETF RFC 9110 Additional Status Codes", package: "ietf-rfc-9110")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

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
- `IETF.RFC.9110.Allow` (struct)
- `IETF.RFC.9110.Authentication` (enum)
- `IETF.RFC.9110.Authentication.Challenge` (struct)
- `IETF.RFC.9110.Authentication.Challenge.Coder` (struct)
- `IETF.RFC.9110.Authentication.Challenge.Coder.Failure` (typealias)
- `IETF.RFC.9110.Authentication.Challenge.Coder.Output` (typealias)
- `IETF.RFC.9110.Authentication.Challenge.List` (enum)
- `IETF.RFC.9110.Authentication.Challenge.List.Coder` (struct)
- `IETF.RFC.9110.Authentication.Challenge.List.Coder.Failure` (typealias)
- `IETF.RFC.9110.Authentication.Challenge.List.Coder.Output` (typealias)
- `IETF.RFC.9110.Authentication.Credentials` (struct)
- `IETF.RFC.9110.Authentication.Credentials.Coder` (struct)
- `IETF.RFC.9110.Authentication.Credentials.Coder.Failure` (typealias)
- `IETF.RFC.9110.Authentication.Credentials.Coder.Output` (typealias)
- `IETF.RFC.9110.Authentication.Credentials.Error` (enum)
- `IETF.RFC.9110.Authentication.Error` (enum)
- `IETF.RFC.9110.Authentication.Parameters` (struct)
- `IETF.RFC.9110.Authentication.Parameters.Coder` (struct)
- `IETF.RFC.9110.Authentication.Parameters.Coder.Failure` (typealias)
- `IETF.RFC.9110.Authentication.Parameters.Coder.Output` (typealias)
- `IETF.RFC.9110.Authentication.Parameters.Error` (enum)
- `IETF.RFC.9110.Authentication.Payload` (enum)
- `IETF.RFC.9110.Authentication.Protection` (enum)
- `IETF.RFC.9110.Authentication.Protection.Space` (struct)
- `IETF.RFC.9110.Authentication.Scheme` (struct)
- `IETF.RFC.9110.Authentication.Token68` (struct)
- `IETF.RFC.9110.Authentication.Token68.Error` (enum)
- `IETF.RFC.9110.Comment` (struct)
- `IETF.RFC.9110.Comment.Content` (enum)
- `IETF.RFC.9110.Content` (enum)
- `IETF.RFC.9110.Content.Identity` (enum)
- `IETF.RFC.9110.Content.Length` (struct)
- `IETF.RFC.9110.Content.Length.Error` (enum)
- `IETF.RFC.9110.Content.Location` (struct)
- `IETF.RFC.9110.Expect` (struct)
- `IETF.RFC.9110.Expect.Expectation` (struct)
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
- `IETF.RFC.9110.Location` (struct)
- `IETF.RFC.9110.MaxForwards` (struct)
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
- `IETF.RFC.9110.Parameter.Octets` (struct)
- `IETF.RFC.9110.Parameter.Octets.Failure` (typealias)
- `IETF.RFC.9110.Parameter.Octets.Output` (typealias)
- `IETF.RFC.9110.Parameter.Prefixed` (struct)
- `IETF.RFC.9110.Parameter.Prefixed.Failure` (typealias)
- `IETF.RFC.9110.Parameter.Value` (struct)
- `IETF.RFC.9110.Parameter.Value.Failure` (typealias)
- `IETF.RFC.9110.Parameter.Value.Output` (typealias)
- `IETF.RFC.9110.Precondition` (enum)
- `IETF.RFC.9110.Precondition.Extent` (enum)
- `IETF.RFC.9110.Precondition.Outcome` (enum)
- `IETF.RFC.9110.Precondition.Selected` (struct)
- `IETF.RFC.9110.Precondition.Selected.Modification` (struct)
- `IETF.RFC.9110.Precondition.Tags` (enum)
- `IETF.RFC.9110.Product` (struct)
- `IETF.RFC.9110.Product.Identifiers` (struct)
- `IETF.RFC.9110.Product.Identifiers.Element` (enum)
- `IETF.RFC.9110.QuotedString` (enum)
- `IETF.RFC.9110.QuotedString.Coder` (struct)
- `IETF.RFC.9110.QuotedString.Coder.Failure` (typealias)
- `IETF.RFC.9110.QuotedString.Coder.Output` (typealias)
- `IETF.RFC.9110.QuotedString.Error` (enum)
- `IETF.RFC.9110.QuotedString.Octets` (struct)
- `IETF.RFC.9110.QuotedString.Octets.Failure` (typealias)
- `IETF.RFC.9110.QuotedString.Octets.Output` (typealias)
- `IETF.RFC.9110.RWS` (enum)
- `IETF.RFC.9110.RWS.Coder` (struct)
- `IETF.RFC.9110.RWS.Coder.Failure` (typealias)
- `IETF.RFC.9110.RWS.Coder.Output` (typealias)
- `IETF.RFC.9110.RWS.Error` (enum)
- `IETF.RFC.9110.Range` (struct)
- `IETF.RFC.9110.Range.Accept` (struct)
- `IETF.RFC.9110.Range.Answer` (enum)
- `IETF.RFC.9110.Range.Combination` (enum)
- `IETF.RFC.9110.Range.Content` (struct)
- `IETF.RFC.9110.Range.Policy` (struct)
- `IETF.RFC.9110.Range.Policy.Excess` (enum)
- `IETF.RFC.9110.Range.Spec` (enum)
- `IETF.RFC.9110.Range.Spec.IntRange` (struct)
- `IETF.RFC.9110.Range.Spec.Other` (struct)
- `IETF.RFC.9110.Range.Transfer` (struct)
- `IETF.RFC.9110.Range.Unit` (struct)
- `IETF.RFC.9110.Referer` (struct)
- `IETF.RFC.9110.Representation` (enum)
- `IETF.RFC.9110.Representation.Encoding` (struct)
- `IETF.RFC.9110.Representation.Language` (struct)
- `IETF.RFC.9110.Representation.Validator` (enum)
- `IETF.RFC.9110.Representation.Validator.EntityTag` (struct)
- `IETF.RFC.9110.Representation.Validator.EntityTag.Coder` (struct)
- `IETF.RFC.9110.Representation.Validator.EntityTag.Coder.Failure` (typealias)
- `IETF.RFC.9110.Representation.Validator.EntityTag.Coder.Output` (typealias)
- `IETF.RFC.9110.Representation.Validator.EntityTag.Error` (enum)
- `IETF.RFC.9110.Representation.Validator.Strength` (enum)
- `IETF.RFC.9110.Retry` (enum)
- `IETF.RFC.9110.Status` (struct)
- `IETF.RFC.9110.Status.Reason` (struct)
- `IETF.RFC.9110.TE` (struct)
- `IETF.RFC.9110.TE.TransferCoding` (struct)
- `IETF.RFC.9110.Target` (enum)
- `IETF.RFC.9110.Target.Error` (enum)
- `IETF.RFC.9110.Token` (struct)
- `IETF.RFC.9110.Token.Coder` (struct)
- `IETF.RFC.9110.Token.Coder.Failure` (typealias)
- `IETF.RFC.9110.Token.Coder.Output` (typealias)
- `IETF.RFC.9110.Token.Error` (enum)
- `IETF.RFC.9110.Trailer` (struct)
- `IETF.RFC.9110.Upgrade` (struct)
- `IETF.RFC.9110.Upgrade.Protocol` (struct)
- `IETF.RFC.9110.Version` (struct)
- `IETF.RFC.9110.Version.Digit` (enum)
- `IETF.RFC.9110.Version.Error` (enum)
- `IETF.RFC.9110.Via` (struct)
- `IETF.RFC.9110.Via.Member` (struct)

### IETF_RFC_9110_Additional_Status_Codes

- `IETF.RFC.6585` (enum)
- `IETF.RFC.7725` (enum)
- `IETF.RFC.8297` (enum)
- `IETF.RFC.8470` (enum)

### IETF_RFC_9110_Byteranges

- `IETF.RFC.9110.Range.Byteranges` (struct)
- `IETF.RFC.9110.Range.Byteranges.Error` (enum)
- `IETF.RFC.9110.Range.Byteranges.Part` (struct)

## Left out

- Sections 1.1, 1.2, 1.3 and 1.4: advice that code cannot carry out. They say what the document is for, where it comes from and which documents it replaces, and ask nothing of a program.
- Sections 2.1 and 2.2: advice that code cannot carry out. They explain the notation of the grammar and the words of requirement, and who is meant by each.
- Section 2.4: advice that code cannot carry out. It lets a recipient choose whether to recover from what is invalid, and names no recovery.
- Sections 3, 3.1, 3.2, 3.3, 3.5, 3.6 and 3.7: advice that code cannot carry out. They define words (resource, representation, connection, client, server, proxy, gateway, tunnel) that the later sections use, and ask nothing that a later section does not state.
- Sections 3.8 and 7.3.1: in another package: rule-codes/ietf-rfc-9111, which holds what a cache may store and use
- Section 3.9: advice that code cannot carry out. It is an example of one exchange in HTTP/1.1.
- Section 4 and the rules `URI-reference`, `absolute-URI`, `relative-part`, `authority`, `uri-host`, `port`, `path-abempty`, `segment` and `query`: in another package: rule-codes/ietf-rfc-3986, from which the section takes these rules
- Section 4.2: advice that code cannot carry out. It is a table of the two schemes, which the sections below it define.
- Section 4.2.3: in another package: rule-codes/ietf-rfc-3986, whose URI.normalized leaves out the default port of http and https and writes an empty path as a slash
- Section 4.3: advice that code cannot carry out. It introduces the idea of authority over a resource, which the sections below it define.
- Section 4.3.1: in another package: rule-codes/ietf-rfc-6454, whose Origin.Triple is the scheme, host and port with the default port filled in
- Section 4.3.2: in another package: rule-codes/http-client, which connects to the host and port of an address
- Section 4.3.3: in another package: rule-codes/http-client and rule-codes/tls, which connect to a host and secure the connection
- Sections 4.3.4 and 4.3.5: in another package: rule-codes/ietf-rfc-9525, which holds the reference identities a certificate is compared with
- Sections 5.4 and 17.5: in another package: rule-codes/ietf-rfc-9112, whose Message.Limits bound the lines and sections that are read
- Section 6.1: in another package: rule-codes/ietf-rfc-9112, rule-codes/ietf-rfc-9113 and rule-codes/ietf-rfc-9114, one for each version, which frame messages
- Section 6.5.1: advice that code cannot carry out. Whether a field may stand in a trailer, or be merged into the header, is said by the definition of that field, which the one who sends or merges it has to know. Trailers are a type of their own here, and nothing merges them.
- Section 6.6: advice that code cannot carry out. It introduces the two sections below it.
- Sections 7, 7.3, 7.3.2 and 7.7: advice that code cannot carry out. They describe the choices of a client or a proxy that follow from its own configuration: where a request goes, and whether content is transformed on the way. No message states them.
- Section 7.1: in another package: rule-codes/ietf-rfc-9112, whose Request.Target reads and writes each form of the request target
- Section 7.3.3: in another package: rule-codes/http-client, which sends a request to the origin of its address
- Section 7.4: in another package: rule-codes/http-server, whose Canonical decides what a request for another host is answered with
- Section 7.5: in another package: rule-codes/ietf-rfc-9112, whose Connection.Pipeline matches responses to requests, and rule-codes/ietf-rfc-9113 and rule-codes/ietf-rfc-9114, which match them by stream
- Sections 8.1 and 8.2: advice that code cannot carry out. They say how the fields defined below them describe the data of a representation.
- Section 8.3.3: in another package: rule-codes/ietf-rfc-2046, which reads and writes multipart content
- Section 8.4.1.2: in another package: rule-codes/ietf-rfc-1950 and rule-codes/ietf-rfc-1951, which define the format
- Section 8.5.1 and the rule `language-tag`: in another package: rule-codes/ietf-rfc-5646, from which the section takes the rule
- Sections 8.8.3.1 and 8.8.3.3: advice that code cannot carry out. How a tag is made is the choice of the author of a service; the second section is an example of that choice.
- Sections 10.1, 10.2 and 14.5: advice that code cannot carry out. They introduce the fields defined below them, or, for a partial PUT, describe a private agreement between a client and a server that the document does not define.
- Section 10.1.2 and the rules `From` and `mailbox`: in another package: rule-codes/ietf-rfc-5322, from which the section takes the mailbox that is the whole value of the field
- Sections 12 and 12.2: advice that code cannot carry out. They describe the ways to negotiate. For the reactive way, in which the user agent chooses from a list, the document defines no mechanism.
- Section 15.4: in another package: rule-codes/http-client, whose Redirect follows a redirect: it changes the method and the fields as the section says and stops a loop
- Sections 16, 16.1.1, 16.1.2, 16.2.1, 16.2.2, 16.3, 16.3.1, 16.3.2, 16.3.2.1, 16.3.2.2, 16.4.1, 16.4.2, 16.5.1, 16.5.2, 16.6.1, 16.6.2 and 16.7: advice that code cannot carry out. They tell authors of specifications how to define and register a new method, status, field, scheme, range unit, coding or protocol.
- Sections 17, 17.1, 17.2, 17.3, 17.4, 17.6, 17.7, 17.8, 17.9, 17.10, 17.11, 17.12, 17.13, 17.14, 17.16, 17.16.1, 17.16.2, 17.16.3 and 17.16.4: advice that code cannot carry out. They warn those who build and run clients, servers and proxies of risks, and name no check of a message.
- Sections 18, 18.1, 18.2, 18.3, 18.4, 18.5, 18.6, 18.7, 18.8, 18.9 and 18.10: advice that code cannot carry out. They ask the keeper of the registries, IANA, to update them.
- Appendix A: advice that code cannot carry out. It repeats the grammar of the sections, whose rules are each counted by themselves.
- Appendices B.1, B.2, B.3, B.4, B.5, B.6, B.7, B.8 and B.9: advice that code cannot carry out. They list what changed since earlier documents; what holds now is in the sections.
