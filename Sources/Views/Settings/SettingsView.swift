import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.colorScheme) var colorScheme

    @ObservedObject private var permissionService = PermissionService.shared
    @ObservedObject private var hotkeyService = HotkeyService.shared

    @State private var showClearDataAlert: Bool = false
    @State private var storageText: String = "计算中..."

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: AppTheme.cardSpacing + 4) {
                hotkeySection
                recordingSection
                permissionSection
                dataSection
                aboutSection
            }
            .padding(.horizontal, AppTheme.pagePadding)
            .padding(.vertical, AppTheme.cardPadding)
        }
        .onAppear {
            permissionService.refreshAll()
            storageText = appState.storageSize()
        }
    }

    // MARK: - Section Header

    private func sectionHeader(_ title: String) -> some View {
        Text(title.uppercased())
            .font(AppTheme.captionFont.weight(.bold))
            .foregroundColor(AppTheme.purple)
            .tracking(0.8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 4)
            .padding(.bottom, 2)
    }

    // MARK: - 1. Hotkey Section

    private var hotkeySection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionHeader("快捷键")

            VStack(spacing: 0) {
                HStack {
                    Text("录音快捷键")
                        .font(AppTheme.bodyFont)

                    Spacer()

                    if hotkeyService.isListeningForNewHotkey {
                        HotkeyEditingLabel()
                    } else {
                        KeyCapView(text: hotkeyDisplayText)
                    }
                }
                .padding(.vertical, 8)
                .padding(.horizontal, AppTheme.cardPadding)
                .contentShape(Rectangle())
                .onTapGesture {
                    hotkeyService.startListeningForNewHotkey()
                    hotkeyService.onNewHotkeyCaptured = { keyCode, modifiers in
                        appState.updateHotkey(keyCode: keyCode, modifiers: modifiers)
                        appState.showToastMessage("快捷键已更新")
                    }
                }

                Divider().padding(.horizontal, AppTheme.cardPadding)

                HStack {
                    Button {
                        appState.updateHotkey(keyCode: 49, modifiers: 524288)
                        hotkeyService.stopListeningForNewHotkey()
                        appState.showToastMessage("已恢复默认快捷键")
                    } label: {
                        Text("恢复默认快捷键")
                            .font(AppTheme.captionFont)
                            .foregroundColor(AppTheme.purple)
                    }
                    .buttonStyle(.plain)

                    Spacer()
                }
                .padding(.vertical, 8)
                .padding(.horizontal, AppTheme.cardPadding)
            }
            .background(AppTheme.cardBackground(colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
            .shadow(color: AppTheme.cardShadow(colorScheme), radius: 4, x: 0, y: 2)
            .onKeyPress(.escape) {
                if hotkeyService.isListeningForNewHotkey {
                    hotkeyService.stopListeningForNewHotkey()
                    return .handled
                }
                return .ignored
            }
        }
    }

    private var hotkeyDisplayText: String {
        appState.hotkeyDisplayText
    }

    // MARK: - 2. Recording Section

    private var recordingSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionHeader("录音")

            VStack(spacing: 0) {
                HStack {
                    Text("触发模式")
                        .font(AppTheme.bodyFont)

                    Spacer()

                    Picker("", selection: $appState.recordMode) {
                        Text("点击切换").tag("toggle")
                        Text("按住说话").tag("hold")
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 160)
                    .tint(AppTheme.purple)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, AppTheme.cardPadding)

                Text(appState.recordMode == "toggle"
                     ? "按一次快捷键开始录音，再按一次结束录音并转写。"
                     : "按住快捷键录音，松开后自动结束并转写。")
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppTheme.cardPadding)
                    .padding(.bottom, 10)
            }
            .background(AppTheme.cardBackground(colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
            .shadow(color: AppTheme.cardShadow(colorScheme), radius: 4, x: 0, y: 2)
        }
    }

    // MARK: - 3. Permission Section

    private var permissionSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionHeader("权限状态")

            VStack(spacing: 0) {
                permissionRow(
                    icon: "mic.fill",
                    title: "麦克风权限",
                    granted: permissionService.microphoneGranted
                )

                if !permissionService.microphoneGranted {
                    Button {
                        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone")!)
                    } label: {
                        Text("请在系统设置 > 隐私与安全性 > 麦克风中允许本应用。")
                            .font(.system(size: 11, weight: .regular, design: .rounded))
                            .foregroundColor(AppTheme.purple)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, AppTheme.cardPadding)
                    .padding(.bottom, 6)
                }

                Divider().padding(.horizontal, AppTheme.cardPadding)

                permissionRow(
                    icon: "hand.raised.fill",
                    title: "辅助功能权限",
                    granted: permissionService.accessibilityGranted
                )

                if !permissionService.accessibilityGranted {
                    Button {
                        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
                    } label: {
                        Text("请在系统设置 > 隐私与安全性 > 辅助功能中允许本应用。")
                            .font(.system(size: 11, weight: .regular, design: .rounded))
                            .foregroundColor(AppTheme.purple)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, AppTheme.cardPadding)
                    .padding(.bottom, 6)
                }
            }
            .background(AppTheme.cardBackground(colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
            .shadow(color: AppTheme.cardShadow(colorScheme), radius: 4, x: 0, y: 2)
        }
    }

    private func permissionRow(icon: String, title: String, granted: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(AppTheme.purple)
                .frame(width: 20)

            Text(title)
                .font(AppTheme.bodyFont)

            Spacer()

            HStack(spacing: 4) {
                Image(systemName: granted ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 14))
                    .foregroundColor(granted ? AppTheme.success : AppTheme.error)

                Text(granted ? "已开启" : "未开启")
                    .font(AppTheme.captionFont)
                    .foregroundColor(granted ? AppTheme.success : AppTheme.error)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, AppTheme.cardPadding)
    }

    // MARK: - 4. Data Section

    private var dataSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionHeader("数据")

            VStack(spacing: 0) {
                HStack {
                    Text("存储占用")
                        .font(AppTheme.bodyFont)

                    Spacer()

                    Text(storageText)
                        .font(AppTheme.bodyFont)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, AppTheme.cardPadding)

                Divider().padding(.horizontal, AppTheme.cardPadding)

                HStack {
                    Button {
                        showClearDataAlert = true
                    } label: {
                        Text("清除所有数据")
                            .font(AppTheme.bodyFont)
                            .foregroundColor(AppTheme.error)
                    }
                    .buttonStyle(.plain)

                    Spacer()
                }
                .padding(.vertical, 8)
                .padding(.horizontal, AppTheme.cardPadding)
            }
            .background(AppTheme.cardBackground(colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
            .shadow(color: AppTheme.cardShadow(colorScheme), radius: 4, x: 0, y: 2)
            .alert("确认清除", isPresented: $showClearDataAlert) {
                Button("取消", role: .cancel) {}
                Button("清除", role: .destructive) {
                    appState.clearAllData()
                    storageText = appState.storageSize()
                }
            } message: {
                Text("确定要清除所有数据吗？此操作不可撤销。")
            }
        }
    }

    // MARK: - 5. About Section

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionHeader("关于")

            VStack(spacing: 0) {
                HStack {
                    Text("版本")
                        .font(AppTheme.bodyFont)

                    Spacer()

                    Text("1.0.0 (Build 1)")
                        .font(AppTheme.bodyFont)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, AppTheme.cardPadding)

                Divider().padding(.horizontal, AppTheme.cardPadding)

                HStack {
                    Text("开机自动启动")
                        .font(AppTheme.bodyFont)

                    Spacer()

                    Toggle("", isOn: $appState.launchAtLogin)
                        .toggleStyle(.switch)
                        .tint(AppTheme.purple)
                        .labelsHidden()
                }
                .padding(.vertical, 8)
                .padding(.horizontal, AppTheme.cardPadding)
            }
            .background(AppTheme.cardBackground(colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
            .shadow(color: AppTheme.cardShadow(colorScheme), radius: 4, x: 0, y: 2)
        }
    }
}

// MARK: - Hotkey Editing Blink Label

private struct HotkeyEditingLabel: View {
    @State private var opacity: Double = 1.0

    var body: some View {
        Text("请按下新快捷键...")
            .font(AppTheme.captionFont)
            .foregroundColor(AppTheme.purple)
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                    opacity = 0.2
                }
            }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
        .frame(width: AppTheme.popoverWidth, height: AppTheme.popoverHeight)
}
