// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Planstrand",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "Planstrand", path: "Sources/Roadsprig",
            resources: [.copy("Artwork")]
        )
    ]
)
