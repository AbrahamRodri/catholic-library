// swift-tools-version: 5.9
//
// LumenDesign: the Lumen Viae look as a Swift package. The app target
// depends on it and never writes a colour, font or motion of its own.

import PackageDescription

let package = Package(
    name: "LumenDesign",
    defaultLocalization: "en",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "LumenDesign", targets: ["LumenDesign"])
    ],
    dependencies: [
        // The base component kit (MIT). Re-exported by Kit.swift, so the app
        // only imports LumenDesign. Below 1.0 a minor version may break, so
        // only patch releases are taken without a look.
        .package(url: "https://github.com/SwiftUIX/SwiftUIX.git", .upToNextMinor(from: "0.3.2"))
    ],
    targets: [
        .target(
            name: "LumenDesign",
            dependencies: [.product(name: "SwiftUIX", package: "SwiftUIX")],
            resources: [
                .copy("Resources/Fonts"),
                .process("Resources/Icons.xcassets")
            ]
        ),
        .testTarget(name: "LumenDesignTests", dependencies: ["LumenDesign"])
    ]
)
