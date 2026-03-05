import SwiftUI
import Combine

struct RecordingFloatView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(spacing: 16) {
            // Recording status display
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .shadow(color: AppTheme.purple.opacity(0.15), radius: 12, x: 0, y: 4)

                Group {
                    switch appState.recordingState {
                    case .hidden:
                        idleContent
                    case .recording:
                        recordingContent
                    case .transcribing:
                        transcribingContent
                    case .success(let message):
                        successContent(message: message)
                    case .failure(let message):
                        failureContent(message: message)
                    }
                }
                .padding(.horizontal, 16)
            }
            .frame(width: 240, height: 80)

            // Record button
            Button {
                if appState.isRecording {
                    appState.stopRecordingAndTranscribe()
                } else {
                    appState.startRecording()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: appState.isRecording ? "stop.fill" : "mic.fill")
                    Text(appState.isRecording ? "停止录音" : "开始录音")
                }
            }
            .buttonStyle(PurpleButtonStyle())
        }
    }

    private var idleContent: some View {
        HStack(spacing: 8) {
            Image(systemName: "mic.fill")
                .font(.system(size: 20))
                .foregroundStyle(AppTheme.purple)

            Text("按下快捷键开始录音")
                .font(AppTheme.bodyFont)
                .foregroundStyle(.secondary)
        }
    }

    private var recordingContent: some View {
        HStack(spacing: 12) {
            WaveformView(levels: appState.audioRecorder.audioLevels)
                .frame(height: 32)

            Text(formattedDuration)
                .font(.system(size: 18, weight: .medium, design: .monospaced))
                .foregroundStyle(.primary)
                .monospacedDigit()

            Spacer()

            Button {
                appState.stopRecordingAndTranscribe()
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 36, height: 36)
                        .shadow(color: Color.black.opacity(0.08), radius: 2, x: 0, y: 1)

                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(AppTheme.error)
                        .frame(width: 14, height: 14)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var transcribingContent: some View {
        HStack(spacing: 10) {
            ProgressView()
                .controlSize(.small)
                .tint(AppTheme.purple)

            Text("Transcribing...")
                .font(AppTheme.bodyFont)
                .foregroundStyle(.secondary)
        }
    }

    private func successContent(message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 20))
                .foregroundStyle(AppTheme.success)

            Text(message)
                .font(AppTheme.bodyFont)
                .foregroundStyle(.primary)
        }
    }

    private func failureContent(message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 20))
                .foregroundStyle(AppTheme.error)

            Text(message)
                .font(AppTheme.bodyFont)
                .foregroundStyle(.primary)
                .lineLimit(2)
        }
    }

    private var formattedDuration: String {
        let d = appState.audioRecorder.duration
        let minutes = Int(d) / 60
        let seconds = Int(d) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    RecordingFloatView()
        .environmentObject(AppState())
        .padding(40)
}
