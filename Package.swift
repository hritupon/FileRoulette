// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "RandomFileSelection",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "RandomFileSelection", targets: ["RandomFileSelection"])
    ],
    targets: [
        .executableTarget(
            name: "RandomFileSelection",
            dependencies: [],
            path: "Sources/RandomFileSelection",
            linkerSettings: [
                .linkedFramework("QuickLookThumbnailing"),
                .linkedFramework("UniformTypeIdentifiers")
            ]
        )
    ]
)
