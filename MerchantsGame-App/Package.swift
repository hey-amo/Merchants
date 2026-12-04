// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MerchantsGame-App",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.executable(name: "MerchantsGame-App", targets: ["App"])],
    dependencies: [.package(path: "../MerchantsGame")],
    targets: [
        .executableTarget(
            name: "App",
            dependencies: [.product(name: "MerchantsGame", package: "MerchantsGame")],
            path: "Sources"
        )
    ]
)
