// swift-tools-version: 5.9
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
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "VibeUITests",
            dependencies: ["VibeUI"],
            path: "VibeUITests"
        )
    ]
)
