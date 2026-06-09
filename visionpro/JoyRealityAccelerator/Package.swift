// swift-tools-version: 5.9
// Joy.jl Reality Accelerator for visionOS
// Tests Strong Parallelism Invariance through spatial Gedankenexperimente

import PackageDescription

let package = Package(
    name: "JoyRealityAccelerator",
    platforms: [
        .visionOS(.v1),
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "JoyColors",
            targets: ["JoyColors"]),
        .library(
            name: "GedankenExperimente",
            targets: ["GedankenExperimente"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "JoyColors",
            dependencies: [],
            path: "Sources/JoyColors"),
        .target(
            name: "GedankenExperimente",
            dependencies: ["JoyColors"],
            path: "Sources/GedankenExperimente"),
        .testTarget(
            name: "JoyColorsTests",
            dependencies: ["JoyColors"],
            path: "Tests/JoyColorsTests"),
        .testTarget(
            name: "SPITests",
            dependencies: ["JoyColors", "GedankenExperimente"],
            path: "Tests/SPITests"),
    ]
)
