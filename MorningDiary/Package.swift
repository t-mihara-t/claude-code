// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MorningDiary",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "MorningDiary",
            targets: ["MorningDiary"]
        ),
    ],
    targets: [
        .target(
            name: "MorningDiary",
            path: "MorningDiary"
        ),
    ]
)
