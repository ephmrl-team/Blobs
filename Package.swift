// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Blobs",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "Blobs", targets: ["Blobs"]),
        .library(name: "BlobsCore", targets: ["BlobsCore"]),
    ],
    targets: [
        .target(
            name: "BlobsCore",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "Blobs",
            dependencies: ["BlobsCore"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "BlobsCoreTests",
            dependencies: ["BlobsCore"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)
