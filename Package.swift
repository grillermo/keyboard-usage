// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "keystats",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.5.0"),
    ],
    targets: [
        .target(name: "KeystatsCore"),
        .executableTarget(
            name: "keystats",
            dependencies: [
                "KeystatsCore",
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
            ]
        ),
        .testTarget(name: "KeystatsCoreTests", dependencies: ["KeystatsCore"]),
        .testTarget(name: "keystatsTests", dependencies: ["keystats"]),
    ]
)
