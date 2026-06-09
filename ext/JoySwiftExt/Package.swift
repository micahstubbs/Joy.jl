// swift-tools-version: 5.9
// JoySwiftExt: Swift Package for SPI-guaranteed color generation with R1 reasoning

import PackageDescription

let package = Package(
    name: "JoySwiftExt",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
        .tvOS(.v15),
        .watchOS(.v8),
        .visionOS(.v1)
    ],
    products: [
        .library(
            name: "JoySwiftExt",
            targets: ["JoySwiftExt"]
        ),
        .library(
            name: "JoyMetal",
            targets: ["JoyMetal"]
        ),
        .library(
            name: "JoyR1Bridge",
            targets: ["JoyR1Bridge"]
        )
    ],
    dependencies: [
        // AIProxy for secure R1 API access
        .package(url: "https://github.com/lzell/AIProxySwift.git", from: "1.0.0"),
    ],
    targets: [
        // Core SPI color generation
        .target(
            name: "JoySwiftExt",
            dependencies: [],
            path: "Sources/JoySwiftExt"
        ),

        // Metal GPU acceleration for Apple Silicon
        .target(
            name: "JoyMetal",
            dependencies: ["JoySwiftExt"],
            path: "Sources/JoyMetal",
            resources: [
                .process("Shaders")
            ]
        ),

        // DeepSeek R1 reasoning bridge
        .target(
            name: "JoyR1Bridge",
            dependencies: [
                "JoySwiftExt",
                .product(name: "AIProxy", package: "AIProxySwift")
            ],
            path: "Sources/JoyR1Bridge"
        ),

        // Tests
        .testTarget(
            name: "JoySwiftExtTests",
            dependencies: ["JoySwiftExt", "JoyMetal"]
        )
    ]
)
