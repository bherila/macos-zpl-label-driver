// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LabelCore",
    platforms: [.macOS("26.0")],
    products: [
        .library(name: "LabelCore", targets: ["LabelCore"]),
        .library(name: "LabelScheduler", targets: ["LabelScheduler"]),
        .executable(name: "label-core-lab", targets: ["LabelCoreLab"]),
        .executable(name: "labelprobe", targets: ["LabelCaptureProbe"]),
        .executable(name: "labelcapture-filter", targets: ["LabelCaptureFilter"]),
    ],
    targets: [
        .target(name: "LabelCore"),
        .executableTarget(name: "LabelCoreLab", dependencies: ["LabelCore"]),
        .executableTarget(name: "LabelCaptureProbe", dependencies: ["LabelCore"]),
        .target(
            name: "CUPSOptionBridge",
            path: "Sources/CUPSOptionBridge",
            publicHeadersPath: "include",
            linkerSettings: [.linkedLibrary("cups")]
        ),
        .executableTarget(name: "LabelCaptureFilter", dependencies: ["LabelCore", "CUPSOptionBridge"]),
        .target(
            name: "CUPSSchedulerBridge",
            path: "Sources/CUPSSchedulerBridge",
            publicHeadersPath: "include",
            linkerSettings: [.linkedLibrary("cups")]
        ),
        .target(name: "LabelScheduler", dependencies: ["LabelCore", "CUPSSchedulerBridge"]),
        .testTarget(name: "LabelSchedulerTests", dependencies: ["LabelScheduler"]),
        .testTarget(name: "LabelCoreTests", dependencies: ["LabelCore"]),
    ],
    swiftLanguageModes: [.v6]
)
