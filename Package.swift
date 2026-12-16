// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "VibeUI",
    defaultLocalization: "pt-BR",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "VibeUI",
            targets: ["VibeUI"]
        )
    ],
    targets: [
        .executableTarget(
            name: "VibeUI",
            path: "Sources/VibeUI",
            exclude: ["VibeShaders.metal"],
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "VibeUITests",
            dependencies: ["VibeUI"],
            path: "Tests/VibeUITests"
        )
    ],
    swiftLanguageModes: [.v6]
)
