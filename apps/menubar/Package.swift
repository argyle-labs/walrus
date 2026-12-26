// swift-tools-version:6.0
import Foundation
import PackageDescription

let isDev = ProcessInfo.processInfo.environment["WALRUS_VARIANT"] == "dev"
let infoPlist = isDev ? "Bundle/Info-Dev.plist" : "Bundle/Info.plist"
let variantDefines: [SwiftSetting] = isDev ? [.define("WALRUS_DEV")] : []

let package = Package(
    name: "WalrusMenuBar",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://gitea.scottkey.me/argyle-labs/orca-ios.git", revision: "3be8b7575a7908ae21a67638415bda4c3662cafe"),
        .package(url: "https://github.com/apple/swift-openapi-runtime", from: "1.13.4"),
        .package(url: "https://github.com/apple/swift-openapi-urlsession", from: "1.4.0"),
        .package(url: "https://github.com/apple/swift-http-types", from: "1.0.0"),
    ],
    targets: [
        .target(
            name: "MenuBarCore",
            dependencies: [
                .product(name: "OrcaAPI", package: "orca-ios"),
                .product(name: "OrcaKit", package: "orca-ios"),
                .product(name: "OpenAPIRuntime", package: "swift-openapi-runtime"),
                .product(name: "OpenAPIURLSession", package: "swift-openapi-urlsession"),
                .product(name: "HTTPTypes", package: "swift-http-types"),
            ],
            swiftSettings: variantDefines
        ),
        .executableTarget(
            name: "WalrusMenuBar",
            dependencies: ["MenuBarCore"],
            swiftSettings: variantDefines,
            linkerSettings: [
                .unsafeFlags(["-Xlinker", "-sectcreate", "-Xlinker", "__TEXT", "-Xlinker", "__info_plist", "-Xlinker", infoPlist]),
            ]
        ),
        .testTarget(name: "MenuBarCoreTests", dependencies: ["MenuBarCore"]),
    ]
)
