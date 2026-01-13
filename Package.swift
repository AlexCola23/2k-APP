// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NBA2KBoxScoreScanner",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "NBA2KBoxScoreScanner",
            targets: ["NBA2KBoxScoreScanner"]
        )
    ],
    targets: [
        .target(
            name: "NBA2KBoxScoreScanner",
            path: "NBA2KBoxScoreScanner/Sources"
        )
    ]
)
