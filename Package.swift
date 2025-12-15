// swift-tools-version: 5.9
// FitTrack iOS Fitness App

import PackageDescription

let package = Package(
    name: "FitTrack",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "FitTrack",
            targets: ["FitTrack"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "FitTrack",
            dependencies: [],
            path: "FitTrack"
        ),
    ]
)
