import SwiftUI

struct RecordingFloatPanelContent: View {
    @ObservedObject var appState: AppState

    // Animations
    @State private var glowPhase: CGFloat = 0
    @State private var breathe: CGFloat = 0
    @State private var shimmerAngle: Double = -60
    @State private var appeared = false

    private let pillWidth: CGFloat = 200
    private let pillHeight: CGFloat = 44

    var body: some View {
        ZStack {
            // Layer 1: Outer breathing glow
            if !appState.recordingState.isHidden {
                neonGlowBackground
            }

            // Layer 2: Dark pill body
            capsuleBody

            // Layer 3: Neon border with rotating gradient
            neonBorder

            // Layer 4: Edge shimmer sparkle
            if case .recording = appState.recordingState {
                edgeShimmer
            }

            // Layer 5: Content
            Group {
                switch appState.recordingState {
                case .hidden:
                    EmptyView()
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
            .padding(.horizontal, 20)
        }
        .frame(width: pillWidth, height: pillHeight)
        .scaleEffect(appeared ? 1.0 : 0.5)
        .opacity(appeared ? 1.0 : 0)
        .animation(.spring(response: 0.45, dampingFraction: 0.72), value: appeared)
        .onAppear {
            withAnimation { appeared = true }
            startAnimations()
        }
    }

    // MARK: - Outer Glow

    private var neonGlowBackground: some View {
        ZStack {
            Capsule()
                .fill(AppTheme.purple.opacity(0.12 + breathe * 0.1))
                .blur(radius: 24 + breathe * 8)
                .scaleEffect(1.2 + breathe * 0.06)

            Capsule()
                .fill(AppTheme.purpleLight.opacity(0.08 + breathe * 0.06))
                .blur(radius: 12 + breathe * 4)
                .scaleEffect(1.08 + breathe * 0.03)
        }
    }

    // MARK: - Pill Body

    private var capsuleBody: some View {
        Capsule()
            .fill(
                RadialGradient(
                    colors: [
                        Color(red: 0.10, green: 0.07, blue: 0.16),
                        Color(red: 0.05, green: 0.03, blue: 0.10),
                        Color(red: 0.02, green: 0.01, blue: 0.05)
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: 160
                )
            )
    }

    // MARK: - Neon Border

    private var neonBorder: some View {
        Capsule()
            .stroke(
                AngularGradient(
                    colors: [
                        AppTheme.purpleLight.opacity(0.7),
                        AppTheme.purple.opacity(0.4 + breathe * 0.2),
                        AppTheme.purpleDark.opacity(0.25),
                        AppTheme.purple.opacity(0.3),
                        AppTheme.purpleLight.opacity(0.5 + breathe * 0.3),
                        AppTheme.purpleDark.opacity(0.3),
                        AppTheme.purpleLight.opacity(0.7)
                    ],
                    center: .center,
                    startAngle: .degrees(glowPhase),
                    endAngle: .degrees(glowPhase + 360)
                ),
                lineWidth: 1.5
            )
            .overlay(
                // Soft inner glow along the edge
                Capsule()
                    .stroke(
                        AppTheme.purpleLight.opacity(0.12 + breathe * 0.08),
                        lineWidth: 5
                    )
                    .blur(radius: 5)
            )
    }

    // MARK: - Edge Shimmer

    private var edgeShimmer: some View {
        Capsule()
            .stroke(Color.clear, lineWidth: 2)
            .overlay(
                Capsule()
                    .stroke(
                        LinearGradient(
                            stops: [
                                .init(color: .clear, location: 0),
                                .init(color: .clear, location: max(0, shimmerPosition - 0.08)),
                                .init(color: .white.opacity(0.5), location: shimmerPosition - 0.02),
                                .init(color: .white.opacity(0.9), location: shimmerPosition),
                                .init(color: .white.opacity(0.5), location: shimmerPosition + 0.02),
                                .init(color: .clear, location: min(1, shimmerPosition + 0.08)),
                                .init(color: .clear, location: 1)
                            ],
                            startPoint: shimmerStart,
                            endPoint: shimmerEnd
                        ),
                        lineWidth: 2
                    )
                    .blur(radius: 1.5)
            )
            .overlay(
                // Bright dot that travels along the edge
                Capsule()
                    .stroke(
                        LinearGradient(
                            stops: [
                                .init(color: .clear, location: 0),
                                .init(color: .clear, location: max(0, shimmerPosition - 0.03)),
                                .init(color: .white.opacity(0.95), location: shimmerPosition),
                                .init(color: .clear, location: min(1, shimmerPosition + 0.03)),
                                .init(color: .clear, location: 1)
                            ],
                            startPoint: shimmerStart,
                            endPoint: shimmerEnd
                        ),
                        lineWidth: 1.5
                    )
            )
    }

    private var shimmerPosition: CGFloat {
        // Map shimmerAngle (-60...420) to 0...1
        let normalized = (shimmerAngle + 60) / 480
        return min(max(normalized, 0), 1)
    }

    private var shimmerStart: UnitPoint {
        .leading
    }

    private var shimmerEnd: UnitPoint {
        .trailing
    }

    // MARK: - Recording Content

    private var recordingContent: some View {
        RainbowWaveformView(
            levels: appState.audioRecorder.audioLevels,
            barCount: 30,
            barWidth: 2.5,
            barSpacing: 1.5,
            maxBarHeight: 22,
            minBarHeight: 3
        )
    }

    // MARK: - Transcribing Content

    private var transcribingContent: some View {
        HStack(spacing: 10) {
            ProgressView()
                .controlSize(.small)
                .tint(AppTheme.purpleLight)

            Text("Transcribing...")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
        }
    }

    // MARK: - Success Content

    private func successContent(message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 16))
                .foregroundStyle(AppTheme.success)

            Text(message)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
        }
    }

    // MARK: - Failure Content

    private func failureContent(message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 16))
                .foregroundStyle(AppTheme.error)

            Text(message)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
                .lineLimit(1)
        }
    }

    // MARK: - Animations

    private func startAnimations() {
        // Breathing glow
        withAnimation(
            .easeInOut(duration: 2.0)
            .repeatForever(autoreverses: true)
        ) {
            breathe = 1.0
        }

        // Rotating border gradient
        withAnimation(
            .linear(duration: 4.0)
            .repeatForever(autoreverses: false)
        ) {
            glowPhase = 360
        }

        // Shimmer traveling along edge
        startShimmerLoop()
    }

    private func startShimmerLoop() {
        shimmerAngle = -60
        withAnimation(
            .easeInOut(duration: 2.2)
        ) {
            shimmerAngle = 420
        }

        // Repeat with a pause between shimmers
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) { [self] in
            guard appeared else { return }
            startShimmerLoop()
        }
    }
}
