// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SARView",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "SARView", targets: ["SARView"])],
    targets: [
        .target(
            name: "CTiff",
            path: "Sources/CTiff",
            publicHeadersPath: "include",
            cSettings: [.unsafeFlags(["-I/opt/homebrew/opt/libtiff/include"])],
            linkerSettings: [.unsafeFlags(["-L/opt/homebrew/opt/libtiff/lib", "-ltiff"])]
        ),
        .executableTarget(name: "SARView", dependencies: ["CTiff"]),
        .testTarget(name: "SARViewTests", dependencies: ["CTiff"])
    ]
)
