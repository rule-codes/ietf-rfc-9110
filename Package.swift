// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-9110",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "IETF RFC 9110",
            targets: ["IETF RFC 9110"]
        ),
        .library(name: "IETF RFC 9110 Byteranges", targets: ["IETF RFC 9110 Byteranges"]),
        .library(name: "IETF RFC 9110 Additional Status Codes", targets: ["IETF RFC 9110 Additional Status Codes"]),
    ],
    traits: [
        .trait(name: "Byteranges", description: "Writes and reads multipart/byteranges content"),
        .trait(name: "Coder", description: "Wire coders for RFC 9110 types"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-2046",
            branch: "main",
            traits: [.trait(name: "Coder", condition: .when(traits: ["Byteranges"]))]
        ),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6838", branch: "main"),
        .package(url: "https://github.com/rule-codes/iana-media-types", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/checkpoint", branch: "main"),
        .package(url: "https://github.com/rule-codes/cpu", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/standard-library-extensions",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/coder",
            branch: "main",
            traits: [
                .trait(name: "Checkpoint", condition: .when(traits: ["Coder"])),
                .trait(name: "Choice", condition: .when(traits: ["Coder"])),
                .trait(name: "Either", condition: .when(traits: ["Coder"])),
                .trait(name: "IteratorLeaves", condition: .when(traits: ["Coder"])),
                .trait(name: "Map", condition: .when(traits: ["Coder"])),
                .trait(name: "Pair", condition: .when(traits: ["Coder"])),
                .trait(name: "Predicate", condition: .when(traits: ["Coder"])),
                .trait(name: "Repetition", condition: .when(traits: ["Coder"])),
                .trait(name: "Skip", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main"),
        .package(url: "https://github.com/rule-codes/repetition", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/either", branch: "main"),
        .package(url: "https://github.com/rule-codes/pair", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/parser",
            branch: "main",
            traits: [
                .trait(name: "Always", condition: .when(traits: ["Coder"])),
                .trait(name: "Choice", condition: .when(traits: ["Coder"])),
                .trait(name: "Either", condition: .when(traits: ["Coder"])),
                .trait(name: "Iterator", condition: .when(traits: ["Coder"])),
                .trait(name: "IteratorLeaves", condition: .when(traits: ["Coder"])),
                .trait(name: "Map", condition: .when(traits: ["Coder"])),
                .trait(name: "Pair", condition: .when(traits: ["Coder"])),
                .trait(name: "Predicate", condition: .when(traits: ["Coder"])),
                .trait(name: "Repetition", condition: .when(traits: ["Coder"])),
                .trait(name: "Skip", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(
            url: "https://github.com/rule-codes/serializer",
            branch: "main",
            traits: [
                .trait(name: "Either", condition: .when(traits: ["Coder"])),
                .trait(name: "Map", condition: .when(traits: ["Coder"])),
                .trait(name: "Pair", condition: .when(traits: ["Coder"])),
                .trait(name: "Repetition", condition: .when(traits: ["Coder"])),
            ]
        ),
    ],
    targets: [
        .target(
            name: "IETF RFC 9110",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "IETF RFC 6838", package: "ietf-rfc-6838"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Checkpoint", package: "checkpoint"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(
                    name: "Standard Library Extensions",
                    package: "standard-library-extensions",
                    condition: .when(traits: ["Coder"])
                ),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Coder"])),
                .product(name: "Repetition", package: "repetition", condition: .when(traits: ["Coder"])),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "CPU", package: "cpu"),
                .product(name: "Either", package: "either", condition: .when(traits: ["Coder"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Coder"])),
                .product(name: "Product", package: "product"),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Coder"])),
                .product(name: "Pair", package: "pair", condition: .when(traits: ["Coder"])),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 9110 Tests",
            dependencies: [
                .target(name: "IETF RFC 9110"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "IANA Media Types", package: "iana-media-types"),
                .product(name: "Checkpoint", package: "checkpoint"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Coder"])),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Coder"])),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Coder"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .target(
            name: "IETF RFC 9110 Byteranges",
            dependencies: [
                .target(name: "IETF RFC 9110"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Byteranges"])),
                .product(name: "IETF RFC 2046", package: "ietf-rfc-2046", condition: .when(traits: ["Byteranges"])),
            ]
        ),
        .testTarget(
            name: "IETF RFC 9110 Byteranges Tests",
            dependencies: [
                .target(name: "IETF RFC 9110"),
                .target(name: "IETF RFC 9110 Byteranges"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 2046", package: "ietf-rfc-2046", condition: .when(traits: ["Byteranges"])),
            ]
        ),
        .target(
            name: "IETF RFC 9110 Additional Status Codes",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .target(name: "IETF RFC 9110"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 9110 Additional Status Codes Tests",
            dependencies: [
                .target(name: "IETF RFC 9110 Additional Status Codes"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
