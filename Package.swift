// swift-tools-version: 5.9
import PackageDescription

// Pure Swift port of the dactyl-cc OpenSCAD generator.
//
//   ScadKit      OpenSCAD shape tree + byte-exact .scad writer (no dependencies)
//   KeyGeometry  glm-compatible float math, transforms, keys, switches, caps, connectors
//   DactylCC     the dactyl keyboard design (key layout + case construction pipeline)
//   DactylCLI    argument parsing and file I/O behind the `dactyl` executable
//
// None of the library targets depend on Foundation.
let package = Package(
    name: "Swift3dKeyboardKit",
    products: [
        .library(name: "Swift3dKeyboardKit", targets: ["ScadKit", "KeyGeometry", "DactylCC"]),
        .executable(name: "dactyl", targets: ["dactyl"]),
    ],
    targets: [
        .target(name: "ScadKit"),
        .target(name: "KeyGeometry", dependencies: ["ScadKit"]),
        .target(name: "DactylCC", dependencies: ["KeyGeometry", "ScadKit"]),
        .target(name: "DactylCLI", dependencies: ["DactylCC", "ScadKit"]),
        .executableTarget(name: "dactyl", dependencies: ["DactylCLI"]),

        .testTarget(name: "ScadKitTests", dependencies: ["ScadKit"]),
        .testTarget(
            name: "KeyGeometryTests",
            dependencies: ["KeyGeometry", "ScadKit"],
            // Output of scripts/fixtures.cc (the C++ key and connector helpers), written by scripts/parity.sh.
            exclude: ["Fixtures"]
        ),
        .testTarget(name: "DactylCCTests", dependencies: ["DactylCC", "ScadKit"]),
        .testTarget(
            name: "DactylCLITests",
            dependencies: ["DactylCLI", "DactylCC"],
            // SHA-256 manifests of the C++ program's output, written by scripts/parity.sh.
            exclude: ["Golden"]
        ),
    ]
)
