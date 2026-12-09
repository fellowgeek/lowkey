// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "LowKey",
    platforms: [.macOS(.v26)],
    products: [.executable(name: "LowKey", targets: ["LowKey"])],
    dependencies: [
        .package(url: "https://github.com/argmaxinc/argmax-oss-swift.git", exact: "1.1.0")
    ],
    targets: [
        .executableTarget(name: "LowKey", dependencies: [
            .product(name: "WhisperKit", package: "argmax-oss-swift")
        ]),
        .testTarget(name: "LowKeyTests", dependencies: ["LowKey"])
    ]
)
