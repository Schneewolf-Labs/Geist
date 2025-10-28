// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Geist",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "LlamaCpp",
            targets: ["LlamaCpp"]
        )
    ],
    dependencies: [],
    targets: [
        .target(
            name: "LlamaCpp",
            dependencies: ["llama"],
            path: "Sources/LlamaCpp",
            publicHeadersPath: "include",
            cxxSettings: [
                .define("GGML_USE_METAL"),
                .define("GGML_METAL_NDEBUG"),
                .unsafeFlags(["-fno-objc-arc"]),
            ]
        ),
        .target(
            name: "llama",
            path: "Sources/llama",
            exclude: [
                "CMakeLists.txt",
                "Makefile"
            ],
            sources: [
                "ggml.c",
                "ggml-alloc.c",
                "ggml-backend.c",
                "ggml-quants.c",
                "ggml-metal.m",
                "llama.cpp",
                "unicode.cpp",
                "unicode-data.cpp"
            ],
            resources: [
                .copy("ggml-metal.metal")
            ],
            publicHeadersPath: "include",
            cSettings: [
                .define("GGML_USE_METAL"),
                .define("GGML_METAL_NDEBUG"),
                .headerSearchPath("include"),
            ],
            cxxSettings: [
                .define("GGML_USE_METAL"),
                .define("GGML_METAL_NDEBUG"),
                .headerSearchPath("include"),
            ],
            linkerSettings: [
                .linkedFramework("Foundation"),
                .linkedFramework("Metal"),
                .linkedFramework("MetalKit"),
                .linkedFramework("Accelerate")
            ]
        )
    ],
    cxxLanguageStandard: .cxx11
)
