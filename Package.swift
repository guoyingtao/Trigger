// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "SwiftTrigger",
    platforms: [
        .iOS(.v13),
        .macOS(.v10_15),
        .tvOS(.v13),
        .watchOS(.v6),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "SwiftTrigger", targets: ["SwiftTrigger"]),
    ],
    targets: [
        .target(
            name: "SwiftTrigger",
            resources: [
                .copy("Resources/PrivacyInfo.xcprivacy"),
            ]
        ),
        .testTarget(
            name: "SwiftTriggerTests",
            dependencies: ["SwiftTrigger"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
