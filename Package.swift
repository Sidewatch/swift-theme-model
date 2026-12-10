// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "ThemeModel",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "ThemeModel", targets: ["ThemeModel"]),
        .library(name: "ThemePreview", targets: ["ThemePreview"]),
    ],
    targets: [
        .target(
            name: "ThemeModel", path: "Sources/ThemeModel",
            swiftSettings: [.swiftLanguageMode(.v6)]),
        .target(
            name: "ThemePreview", dependencies: ["ThemeModel"], path: "Sources/ThemePreview",
            swiftSettings: [.swiftLanguageMode(.v6)]),
        .testTarget(
            name: "ThemeModelTests",
            dependencies: ["ThemeModel"],
            path: "Tests/ThemeModelTests",
            resources: [.copy("Fixtures")]
        ),
        .testTarget(name: "ThemePreviewTests", dependencies: ["ThemePreview", "ThemeModel"], path: "Tests/ThemePreviewTests"),
    ]
)
