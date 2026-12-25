// swift-tools-version: 6.2
import PackageDescription

#if os(Windows)
let dependencies: [Package.Dependency] = []
let targets: [Target] = [
    .target(name: "MurmurCore"),
    .target(name: "CWindows", exclude: ["transcribe-LICENSE.txt"]),
    .executableTarget(
        name: "MurmurWindows", dependencies: ["MurmurCore", "CWindows"],
        linkerSettings: [.unsafeFlags(["-Xlinker", "/SUBSYSTEM:WINDOWS", "-Xlinker", "/ENTRY:mainCRTStartup"])]),
    .testTarget(name: "MurmurCoreTests", dependencies: ["MurmurCore"]),
]
#else
let dependencies: [Package.Dependency] = [
    .package(url: "https://github.com/FluidInference/FluidAudio.git", exact: "0.18.8", traits: []),
    .package(url: "https://github.com/sparkle-project/Sparkle.git", exact: "2.11.1"),
]
let targets: [Target] = [
    .target(name: "MurmurCore"),
    .target(name: "MurmurSpeech", dependencies: ["MurmurCore", "FluidAudio"]),
    .executableTarget(
        name: "Murmur", dependencies: ["MurmurCore", "MurmurSpeech", .product(name: "Sparkle", package: "Sparkle")],
        swiftSettings: [.defaultIsolation(MainActor.self)],
        linkerSettings: [.unsafeFlags(["-Xlinker", "-rpath", "-Xlinker", "@executable_path/../Frameworks"])]),
    .executableTarget(name: "murmur-bench", dependencies: ["MurmurCore", "MurmurSpeech"]),
    .testTarget(name: "MurmurCoreTests", dependencies: ["MurmurCore"]),
]
#endif

let package = Package(name: "murmur", platforms: [.macOS(.v15)], dependencies: dependencies, targets: targets, cxxLanguageStandard: .cxx20)
