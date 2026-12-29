// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RcloneMac",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "CloudRelayDomain"),
        .executableTarget(name: "RcloneMac", dependencies: ["CloudRelayDomain"])
    ]
)
