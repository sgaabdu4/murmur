// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "murmur",
    platforms: [.macOS(.v15)],
    dependencies: [
        .package(url: "https://github.com/FluidInference/FluidAudio.git", exact: "0.18.8", traits: [])
    ],
    targets: [
        .target(name: "MurmurCore"),
        .target(name: "MurmurSpeech", dependencies: ["MurmurCore", "FluidAudio"]),
        .executableTarget(
            name: "Murmur", dependencies: ["MurmurCore", "MurmurSpeech"],
            swiftSettings: [.defaultIsolation(MainActor.self)]),
        .executableTarget(name: "murmur-bench", dependencies: ["MurmurCore", "MurmurSpeech"]),
        .testTarget(name: "MurmurCoreTests", dependencies: ["MurmurCore"]),
    ]
)
