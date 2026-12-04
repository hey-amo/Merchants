// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MerchantsApp",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "MerchantsApp",
            targets: ["MerchantsApp"]
        )
    ],
    dependencies: [
        .package(path: "../MerchantsGame")
    ],
    targets: [
        .executableTarget(
            name: "MerchantsApp",
            dependencies: [
                .product(name: "MerchantsGame", package: "MerchantsGame")
            ]
        )
    ]
)
