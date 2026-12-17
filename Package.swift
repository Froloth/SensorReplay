// swift-tools-version: 5.9
// SensorReplay is a standalone GPL-3.0-licensed SDK that iOS/watchOS/macOS test apps embed (Embed & Sign).
// Zero external dependencies — completely decoupled from macOS-only GestureKit and GestureHub.
import PackageDescription

let package = Package(
    name: "SensorReplay",
    platforms: [.iOS(.v17), .watchOS(.v10), .macOS(.v14)],
    products: [.library(name: "SensorReplay", type: .dynamic, targets: ["SensorReplay"])],
    targets: [
        .target(name: "SensorReplay"),
        .testTarget(name: "SensorReplayTests", dependencies: ["SensorReplay"]),
    ]
)
