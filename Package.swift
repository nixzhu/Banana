// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "Banana",
    products: [
        .library(
            name: "Banana",
            targets: ["Banana"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/ibireme/yyjson.git",
            from: "0.13.0"
        ),
    ],
    targets: [
        .target(
            name: "Banana",
            dependencies: [
                .product(
                    name: "yyjson",
                    package: "yyjson"
                ),
            ],
            swiftSettings: [
                .defaultIsolation(nil),
                .enableUpcomingFeature("ExistentialAny"),
                .enableUpcomingFeature("ImmutableWeakCaptures"),
                .enableUpcomingFeature("InferIsolatedConformances"),
                .enableUpcomingFeature("InternalImportsByDefault"),
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            ]
        ),
        .testTarget(
            name: "BananaTests",
            dependencies: ["Banana"]
        ),
    ]
)
