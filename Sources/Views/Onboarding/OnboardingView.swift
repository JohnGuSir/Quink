import SwiftUI

struct OnboardingView: View {
    var onComplete: (() -> Void)? = nil
    @State var currentStep: OnboardingStep = .welcome
    @State private var refreshTimer: Timer?
    @ObservedObject private var permissionService = PermissionService.shared

    var body: some View {
        VStack(spacing: 0) {
            if currentStep != .complete {
                progressIndicator
                    .padding(.top, 24)
                    .padding(.bottom, 16)
            } else {
                Spacer().frame(height: 24)
            }

            ZStack {
                switch currentStep {
                case .welcome:
                    welcomeStep
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing),
                            removal: .move(edge: .leading)
                        ))
                case .microphone:
                    microphoneStep
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing),
                            removal: .move(edge: .leading)
                        ))
                case .accessibility:
                    accessibilityStep
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing),
                            removal: .move(edge: .leading)
                        ))
                case .complete:
                    completeStep
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing),
                            removal: .move(edge: .leading)
                        ))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: 480, height: 360)
        .onAppear {
            // Poll permission status every 2 seconds so we detect changes from System Settings
            refreshTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
                permissionService.refreshAll()
            }
        }
        .onDisappear {
            refreshTimer?.invalidate()
            refreshTimer = nil
        }
    }

    // MARK: - Progress Indicator

    private var progressIndicator: some View {
        HStack(spacing: 0) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(index <= currentStep.rawValue ? AppTheme.purple : Color.clear)
                    .overlay(
                        Circle()
                            .stroke(index <= currentStep.rawValue ? AppTheme.purple : Color.gray.opacity(0.4), lineWidth: 1.5)
                    )
                    .frame(width: 10, height: 10)

                if index < 2 {
                    Rectangle()
                        .fill(index < currentStep.rawValue ? AppTheme.purple : Color.gray.opacity(0.3))
                        .frame(width: 40, height: 2)
                }
            }
        }
    }

    // MARK: - Step 1: Welcome

    private var welcomeStep: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "waveform.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(AppTheme.purpleGradient)

            Text("Quink")
                .font(.system(size: 24, weight: .bold, design: .rounded))

            Text("按下快捷键，语音变文字")
                .font(AppTheme.bodyFont)
                .foregroundStyle(.secondary)

            Spacer()

            Button("开始设置") {
                goToStep(.microphone)
            }
            .buttonStyle(PurpleButtonStyle())

            Spacer().frame(height: 24)
        }
    }

    // MARK: - Step 2: Microphone Permission

    private var microphoneStep: some View {
        VStack(spacing: 14) {
            Spacer()

            Image(systemName: "mic.fill")
                .font(.system(size: 48))
                .foregroundStyle(AppTheme.purple)

            Text("麦克风权限")
                .font(.system(size: 20, weight: .bold, design: .rounded))

            Text("Quink 需要使用麦克风来\n录制您的语音并转写为文字")
                .font(AppTheme.bodyFont)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            if permissionService.microphoneGranted {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(AppTheme.success)
                    Text("麦克风权限已开启")
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.success)
                }
                .transition(.opacity.combined(with: .scale(scale: 0.8)))
            }

            Spacer()

            Button(permissionService.microphoneGranted ? "继续" : "开启麦克风权限") {
                if permissionService.microphoneGranted {
                    goToStep(.accessibility)
                } else {
                    permissionService.requestMicrophone { granted in
                        permissionService.requestSpeechRecognition { _ in }
                        if granted {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                                goToStep(.accessibility)
                            }
                        }
                    }
                }
            }
            .buttonStyle(PurpleButtonStyle())

            if !permissionService.microphoneGranted {
                Button("打开系统麦克风设置") {
                    permissionService.openMicrophoneSettings()
                }
                .font(AppTheme.captionFont)
                .foregroundStyle(AppTheme.purple)
                .buttonStyle(.plain)
                .padding(.top, 4)
            }

            Spacer().frame(height: 24)
        }
    }

    // MARK: - Step 3: Accessibility

    private var accessibilityStep: some View {
        VStack(spacing: 14) {
            Spacer()

            Image(systemName: "accessibility")
                .font(.system(size: 48))
                .foregroundStyle(AppTheme.purple)

            Text("辅助功能权限")
                .font(.system(size: 20, weight: .bold, design: .rounded))

            Text("开启辅助功能可将转写文字\n自动输入到当前应用光标位置")
                .font(AppTheme.bodyFont)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            Text("跳过后将使用剪贴板模式（需手动粘贴）")
                .font(AppTheme.captionFont)
                .foregroundStyle(.tertiary)

            if permissionService.accessibilityGranted {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(AppTheme.success)
                    Text("辅助功能权限已开启")
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.success)
                }
                .transition(.opacity.combined(with: .scale(scale: 0.8)))
            }

            Spacer()

            VStack(spacing: 8) {
                Button(permissionService.accessibilityGranted ? "继续" : "开启辅助功能权限") {
                    if permissionService.accessibilityGranted {
                        goToStep(.complete)
                    } else {
                        permissionService.requestAccessibility()
                    }
                }
                .buttonStyle(PurpleButtonStyle())

                if !permissionService.accessibilityGranted {
                    Button("跳过此步") {
                        permissionService.stopAccessibilityPolling()
                        goToStep(.complete)
                    }
                    .font(AppTheme.captionFont)
                    .foregroundStyle(.secondary)
                    .buttonStyle(.plain)
                }
            }

            Spacer().frame(height: 24)
        }
        .onChange(of: permissionService.accessibilityGranted) { _, granted in
            if granted && currentStep == .accessibility {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    goToStep(.complete)
                }
            }
        }
    }

    // MARK: - Complete

    private var completeStep: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 48))
                .foregroundStyle(AppTheme.success)

            Text("设置完成！")
                .font(.system(size: 22, weight: .bold, design: .rounded))

            Text("按下快捷键开始录音")
                .font(AppTheme.bodyFont)
                .foregroundStyle(.secondary)

            Text("点击菜单栏图标可查看历史记录和设置")
                .font(AppTheme.captionFont)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)

            HStack(spacing: 6) {
                KeyCapView(text: "Option")
                Text("+")
                    .font(AppTheme.captionFont)
                    .foregroundStyle(.secondary)
                KeyCapView(text: "Space")
            }
            .padding(.top, 4)

            Spacer()

            Button("开始使用") {
                onComplete?()
            }
            .buttonStyle(PurpleButtonStyle())

            Spacer().frame(height: 24)
        }
    }

    // MARK: - Navigation

    private func goToStep(_ step: OnboardingStep) {
        withAnimation(.easeInOut(duration: 0.3)) {
            currentStep = step
        }
    }
}

#Preview {
    OnboardingView()
}
