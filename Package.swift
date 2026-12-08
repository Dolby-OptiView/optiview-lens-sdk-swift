// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "optiview-lens-sdk",
    platforms: [
        .iOS(.v13),
        .tvOS(.v13),
        .macOS(.v12),
    ],
    products: [
        .library(name: "LensSDK", targets: ["LensSDK"]),
        .library(name: "LensSDKDev", targets: ["LensSDKDev", "LensSDK"]),
    ],
    targets: [
        .binaryTarget(
            name: "LensSDK",
            url: "https://github.com/Dolby-OptiView/optiview-lens-sdk-swift/releases/download/1.0.0/LensSDK.xcframework.zip",
            checksum: "1910199ccff50b13f5b083a9ed904592d0b7821aee84ef18e4213013b0768baa"
        ),
        .binaryTarget(
            name: "LensSDKDev",
            url: "https://github.com/Dolby-OptiView/optiview-lens-sdk-swift/releases/download/1.0.0/LensSDKDev.xcframework.zip",
            checksum: "6c5973cc7abee57c15a0a9a4fc57fa5a8bc616480ac2a809b85e484fc4e4e312"
        ),
    ]
)
