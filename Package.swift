// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "Breeds",
    platforms: [
        .macOS(.v13),
    ],
    products: [
        .library(
            name: "Breeds",
            targets: ["Breeds"]
        ),
        // regenerates `Sources/Breeds/generated/` from a pinned VBO release
        .executable(
            name: "breeds-generate",
            targets: ["BreedsGenerator"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/swift-lco/Readers.git", branch: "master"),
        .package(url: "https://github.com/swift-lco/Writers.git", branch: "master"),
    ],
    targets: [
        // no dependencies: breed data any package can take
        .target(
            name: "Breeds"
        ),
        .executableTarget(
            name: "BreedsGenerator",
            dependencies: [
                "Breeds",
                .product(name: "Readers", package: "Readers"),
                .product(name: "Writers", package: "Writers"),
            ]
        ),
    ]
)
