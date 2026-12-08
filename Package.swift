// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "NetMonitor",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "NetMonitor", targets: ["NetMonitor"]),
        .library(name: "NetMonitorCore", targets: ["NetMonitorCore"]),
    ],
    dependencies: [
        // 通用 macOS 应用基础设施：防双开、GitHub Releases 更新、关于窗口、开机自启、配置备份、诊断反馈
        .package(url: "https://github.com/arschlochnop/MacAppShell.git", from: "1.0.0"),
    ],
    targets: [
        // 纯逻辑层，不依赖任何 UI 库
        .target(name: "NetMonitorCore"),
        .executableTarget(
            name: "NetMonitor",
            dependencies: [
                "NetMonitorCore",
                .product(name: "MacAppShell", package: "MacAppShell"),
                .product(name: "MacAppShellCore", package: "MacAppShell"),
            ]
        ),
        .testTarget(name: "NetMonitorCoreTests", dependencies: ["NetMonitorCore"]),
    ]
)
