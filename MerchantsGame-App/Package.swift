// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MerchantsGame-App",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "MerchantsGame-App", targets: ["MerchantsGame-App"])],
    dependencies: [.package(path: "../MerchantsGame")],
    targets: [
        .target(
            name: "MerchantsGame-App",
            dependencies: [.product(name: "MerchantsGame", package: "MerchantsGame")],
            path: "Sources"
        ),
        .testTarget(
            name: "MerchantsGame-AppTests",
            dependencies: ["MerchantsGame-App", .product(name: "MerchantsGame", package: "MerchantsGame")],
            path: "Tests"
        )
    ]
)
