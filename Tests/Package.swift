// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "BreedsTests",
    platforms: [
        .macOS(.v13),
    ],
    products: [
        .executable(
            name: "t_breeds",
            targets: ["BreedsTestFlows"]
        ),
    ],
    dependencies: [
        .package(path: ".."),
        .package(url: "https://github.com/swift-tooling/TestFlows.git", branch: "master"),
    ],
    targets: [
        .executableTarget(
            name: "BreedsTestFlows",
            dependencies: [
                .product(name: "Breeds", package: "Breeds"),
                .product(name: "TestFlows", package: "TestFlows"),
            ]
        ),
    ]
)
