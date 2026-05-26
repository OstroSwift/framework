// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "OstroSwift",
    platforms: [
        .macOS(.v14),
        .iOS(.v17)
    ],
    targets: [
        .executableTarget(
            name: "OstroSwift",
            path: "Sources",
            linkerSettings: [
                .linkedLibrary("sqlite3"),
                .linkedFramework("AppKit", .when(platforms: [.macOS])),
                .linkedFramework("UIKit", .when(platforms: [.iOS])),
                .linkedFramework("ApplicationServices", .when(platforms: [.macOS]))
            ]
        ),
        .testTarget(
            name: "OstroSwiftTests",
            dependencies: ["OstroSwift"],
            path: "Tests"
        )
    ]
)
