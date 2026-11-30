// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "DispersionMath",
    platforms: [.iOS(.v17), .macOS(.v14), .watchOS(.v10)],
    products: [
        .library(name: "DispersionMath", targets: ["DispersionMath"])
    ],
    targets: [
        .target(name: "DispersionMath"),
        .testTarget(
            name: "DispersionMathTests",
            dependencies: ["DispersionMath"]
        )
    ]
)
