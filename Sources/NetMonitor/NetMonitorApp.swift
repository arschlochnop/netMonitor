import AppKit
import MacAppShell
import SwiftUI

@main
@MainActor
struct NetMonitorApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    /// 不订阅 Monitor：否则任何状态变化都会让整个菜单栏场景重算
    private let monitor = Monitor.shared

    var body: some Scene {
        MenuBarExtra {
            MenuContentView()
                .environmentObject(monitor)
                .environmentObject(monitor.live)
        } label: {
            MenuBarLabel(live: monitor.live)
        }
        .menuBarExtraStyle(.window)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let singleInstanceGuard = SingleInstanceGuard()
    /// 重复启动的实例：直接退出，不写配置、不启动检测
    private var isDuplicate = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        // 已有实例在运行：唤醒它并退出当前进程，避免两份检测同时跑、重复报警
        if singleInstanceGuard.terminateIfDuplicate() {
            isDuplicate = true
            return
        }
        // 重复启动时打开设置窗口（菜单栏弹出面板无法由程序主动展开）
        singleInstanceGuard.observeActivationRequests {
            WindowManager.shared.showSettings()
        }

        let monitor = Monitor.shared
        // 在线更新替换安装前：停止监听唤醒请求，避免新版本启动时被防双开拦截；并落盘配置
        monitor.updater.onBeforeTerminate = { [weak self] in
            self?.singleInstanceGuard.stopObserving()
            Monitor.shared.saveNow()
        }

        // 打包时 Info.plist 已设置 LSUIElement；直接运行可执行文件时也不显示 Dock 图标
        NSApp.setActivationPolicy(.accessory)
        monitor.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        guard !isDuplicate else { return }
        Monitor.shared.saveNow()
    }
}

/// 菜单栏图标：只订阅整体状态和图标旁文字
@MainActor
struct MenuBarLabel: View {
    @ObservedObject var live: LiveState

    var body: some View {
        Image(nsImage: StatusIcon.image(status: live.overall, text: live.menuBarText))
    }
}
