import SwiftUI

@main
struct MyWisprFlowApp: App {
    @StateObject private var appState = AppState()
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @Environment(\.openWindow) private var openWindow

    var body: some Scene {
        // Main application window
        Window("Quink", id: "main") {
            Group {
                if appState.hasCompletedOnboarding {
                    ContentView()
                } else {
                    OnboardingView(onComplete: {
                        appState.hasCompletedOnboarding = true
                    })
                }
            }
            .environmentObject(appState)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)
        .defaultSize(width: AppTheme.windowWidth, height: AppTheme.windowHeight)
        .defaultPosition(.center)

        // Menu bar icon for quick access
        MenuBarExtra {
            MenuBarContentView(openWindow: { openWindow(id: "main") })
                .environmentObject(appState)
        } label: {
            Image(systemName: "waveform.circle.fill")
                .symbolRenderingMode(.hierarchical)
                .foregroundColor(.purple)
        }
    }
}

/// Lightweight menu bar dropdown with quick actions
struct MenuBarContentView: View {
    @EnvironmentObject var appState: AppState
    var openWindow: () -> Void

    var body: some View {
        Button("打开 Quink") {
            openWindow()
            NSApplication.shared.activate(ignoringOtherApps: true)
        }
        .keyboardShortcut("o", modifiers: .command)

        Divider()

        if appState.isRecording {
            Button("停止录音") { appState.isRecording = false }
        } else {
            Button("开始录音") { appState.isRecording = true }
        }

        Divider()

        Button("退出") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q", modifiers: .command)
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Show as regular app in Dock
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)

        // Set app icon for Dock (needed when running outside .app bundle)
        if let iconURL = Bundle.main.url(forResource: "AppIcon", withExtension: "icns")
            ?? Bundle.main.url(forResource: "MyWisprFlow_MyWisprFlow", withExtension: "bundle")
                .flatMap({ Bundle(url: $0)?.url(forResource: "AppIcon", withExtension: "icns") }) {
            if let icon = NSImage(contentsOf: iconURL) {
                NSApplication.shared.applicationIconImage = icon
            }
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        // Re-open main window when clicking Dock icon
        if !flag {
            for window in sender.windows {
                window.makeKeyAndOrderFront(self)
            }
        }
        return true
    }
}
