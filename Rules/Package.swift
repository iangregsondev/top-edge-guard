// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "Rules",
    platforms: [.macOS(.v27)],
    products: [
        .library(name: "Rules", targets: ["Rules"]),
    ],
    targets: [
        .target(name: "Rules"),
        .testTarget(name: "RulesTests", dependencies: ["Rules"]),
    ],
    swiftLanguageModes: [.v6]
)
