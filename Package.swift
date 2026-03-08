// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "macxer",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "macxer",
            path: "Sources/macxer"
        )
    ]
)
