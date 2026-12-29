// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "PTZUIKit",
    platforms: [
        .iOS(.v15),
        .macOS(.v13),
        .tvOS(.v18),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "PTZUIKit", targets: ["PTZUIKit"]),
    ],
    targets: [
        .target(name: "PTZUIKit"),
        .testTarget(name: "PTZUIKitTests", dependencies: ["PTZUIKit"]),
    ]
)
