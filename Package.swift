// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AgeGateKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "AgeGateKit", targets: ["AgeGateKit"])
    ],
    targets: [
        .target(name: "AgeGateKit", resources: [.copy("PrivacyInfo.xcprivacy")]),
        .testTarget(name: "AgeGateKitTests", dependencies: ["AgeGateKit"]),
    ]
)
