// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CheClaudeDesktopMCP",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/modelcontextprotocol/swift-sdk.git", from: "0.10.0")
    ],
    targets: [
        .executableTarget(
            name: "CheClaudeDesktopMCP",
            dependencies: [
                .product(name: "MCP", package: "swift-sdk")
            ],
            path: "Sources/CheClaudeDesktopMCP"
        )
    ]
)
