// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MyWisprFlow",
    platforms: [
        .macOS(.v14)
    ],
    targets: [
        .executableTarget(
            name: "MyWisprFlow",
            path: "Sources",
            resources: [
                .copy("Resources/AppIcon.icns")
            ]
        )
    ]
)
