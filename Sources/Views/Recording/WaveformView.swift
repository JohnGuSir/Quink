import SwiftUI

// MARK: - Basic Waveform (used in main UI)

struct WaveformView: View {
    let levels: [CGFloat]

    private let barWidth: CGFloat = 4
    private let barSpacing: CGFloat = 3
    private let minHeight: CGFloat = 4
    private let maxHeight: CGFloat = 32

    var body: some View {
        HStack(spacing: barSpacing) {
            ForEach(Array(levels.enumerated()), id: \.offset) { index, level in
                RoundedRectangle(cornerRadius: 2)
                    .fill(AppTheme.purple)
                    .frame(width: barWidth, height: barHeight(for: level))
                    .animation(
                        .spring(response: 0.3, dampingFraction: 0.6)
                            .delay(Double(index) * 0.03),
                        value: level
                    )
            }
        }
    }

    private func barHeight(for level: CGFloat) -> CGFloat {
        let clamped = min(max(level, 0), 1)
        return minHeight + clamped * (maxHeight - minHeight)
    }
}

// MARK: - Rainbow Bouncing Waveform for Float Panel

struct RainbowWaveformView: View {
    let levels: [CGFloat]
    var barCount: Int = 32
    var barWidth: CGFloat = 2.5
    var barSpacing: CGFloat = 1.5
    var maxBarHeight: CGFloat = 22
    var minBarHeight: CGFloat = 3

    // Rainbow color shift animation
    @State private var colorShift: CGFloat = 0

    // RGB values for interpolation
    private static let spectrumRGB: [(r: CGFloat, g: CGFloat, b: CGFloat)] = [
        (1.0, 0.15, 0.25),   // Red
        (1.0, 0.45, 0.15),   // Orange
        (1.0, 0.78, 0.12),   // Yellow
        (0.35, 0.92, 0.3),   // Green
        (0.12, 0.88, 0.82),  // Cyan
        (0.3, 0.5, 1.0),     // Blue
        (0.62, 0.32, 1.0),   // Purple
    ]

    var body: some View {
        HStack(alignment: .center, spacing: barSpacing) {
            ForEach(0..<barCount, id: \.self) { index in
                RainbowBar(
                    level: interpolatedLevel(at: index),
                    color: barColor(at: index),
                    barWidth: barWidth,
                    maxHeight: maxBarHeight,
                    minHeight: minBarHeight
                )
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 3.0).repeatForever(autoreverses: false)) {
                colorShift = 1.0
            }
        }
    }

    // MARK: - Color

    private func barColor(at index: Int) -> Color {
        let pos = (CGFloat(index) / CGFloat(max(barCount - 1, 1)) + colorShift)
            .truncatingRemainder(dividingBy: 1.0)
        return interpolatedSpectrumColor(at: abs(pos))
    }

    private func interpolatedSpectrumColor(at position: CGFloat) -> Color {
        let rgb = Self.spectrumRGB
        let p = min(max(position, 0), 0.999) * CGFloat(rgb.count - 1)
        let lo = Int(p)
        let hi = min(lo + 1, rgb.count - 1)
        let f = p - CGFloat(lo)
        return Color(
            red: rgb[lo].r + (rgb[hi].r - rgb[lo].r) * f,
            green: rgb[lo].g + (rgb[hi].g - rgb[lo].g) * f,
            blue: rgb[lo].b + (rgb[hi].b - rgb[lo].b) * f
        )
    }

    // MARK: - Level

    private func interpolatedLevel(at index: Int) -> CGFloat {
        guard !levels.isEmpty else { return 0.05 }
        let position = CGFloat(index) / CGFloat(max(barCount - 1, 1)) * CGFloat(levels.count - 1)
        let lower = Int(position)
        let upper = min(lower + 1, levels.count - 1)
        let fraction = position - CGFloat(lower)
        let value = levels[lower] * (1 - fraction) + levels[upper] * fraction
        return min(max(value, 0.04), 1.0)
    }
}

// MARK: - Single Bouncing Bar

private struct RainbowBar: View {
    let level: CGFloat
    let color: Color
    let barWidth: CGFloat
    let maxHeight: CGFloat
    let minHeight: CGFloat

    var body: some View {
        let height = minHeight + level * (maxHeight - minHeight)
        RoundedRectangle(cornerRadius: barWidth / 2)
            .fill(color)
            .frame(width: barWidth, height: height)
            .shadow(color: color.opacity(level * 0.6), radius: 2, x: 0, y: 0)
            .animation(
                .interpolatingSpring(stiffness: 300, damping: 12),
                value: level
            )
    }
}

#Preview {
    VStack(spacing: 20) {
        WaveformView(levels: [0.3, 0.7, 0.5, 0.9, 0.4, 0.6, 0.8])
            .frame(height: 40)

        RainbowWaveformView(levels: [0.3, 0.7, 0.5, 0.9, 0.4, 0.6, 0.8])
            .frame(height: 36)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Color.black)
            .clipShape(Capsule())
    }
    .padding()
}
