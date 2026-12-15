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
    targets: [
        .target(
            name: "LumenDesign",
            resources: [
                .copy("Resources/Fonts"),
                .process("Resources/Icons.xcassets")
            ]
        ),
        .testTarget(name: "LumenDesignTests", dependencies: ["LumenDesign"])
    ]
)
