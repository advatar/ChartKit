// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "ChartKit",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "ChartKit",
            targets: ["ChartKit"]
        )
    ],
    targets: [
        .target(
            name: "ChartKit"
        ),
        .testTarget(
            name: "ChartKitTests",
            dependencies: ["ChartKit"]
        )
    ]
)
