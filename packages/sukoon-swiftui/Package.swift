// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SukoonUI",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "SukoonUI", targets: ["SukoonUI"]),
    ],
    targets: [
        // Examples/ lives outside Sources/ on purpose: it is sample code to
        // copy into an app target, not part of the library product.
        .target(name: "SukoonUI", path: "Sources/SukoonUI"),
        .testTarget(name: "SukoonUITests", dependencies: ["SukoonUI"]),
    ]
)
