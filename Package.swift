// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PMDeskAI",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "PMDeskAI",
            resources: [.copy("Artwork")]
        )
    ]
)
