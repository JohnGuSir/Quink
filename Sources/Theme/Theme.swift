import SwiftUI

// MARK: - Purple Soft/Rounded Theme for MyWisprFlow

struct AppTheme {
    // MARK: - Colors
    static let purple = Color(red: 0.486, green: 0.231, blue: 0.929)       // #7C3AED
    static let purpleLight = Color(red: 0.565, green: 0.376, blue: 0.969)  // #9060F7
    static let purpleSoft = Color(red: 0.922, green: 0.898, blue: 0.988)   // #EBE5FC
    static let purpleUltraLight = Color(red: 0.957, green: 0.945, blue: 0.996) // #F4F1FE
    static let purpleDark = Color(red: 0.380, green: 0.145, blue: 0.808)   // #6125CE

    static let success = Color(red: 0.133, green: 0.773, blue: 0.369)      // #22C55E
    static let error = Color(red: 0.937, green: 0.267, blue: 0.267)        // #EF4444
    static let warning = Color(red: 0.961, green: 0.620, blue: 0.043)      // #F59E0B
    static let favorite = Color(red: 0.980, green: 0.804, blue: 0.039)     // #FACD0A

    // MARK: - Adaptive Colors
    static func cardBackground(_ colorScheme: ColorScheme) -> Color {
        colorScheme == .dark
            ? Color.white.opacity(0.06)
            : Color.white.opacity(0.8)
    }

    static func sectionBackground(_ colorScheme: ColorScheme) -> Color {
        colorScheme == .dark
            ? Color.white.opacity(0.03)
            : purpleUltraLight.opacity(0.5)
    }

    static func popoverBackground(_ colorScheme: ColorScheme) -> Color {
        colorScheme == .dark
            ? Color(red: 0.11, green: 0.11, blue: 0.14)
            : Color(red: 0.97, green: 0.96, blue: 0.99)
    }

    // MARK: - Dimensions
    static let popoverWidth: CGFloat = 360
    static let popoverHeight: CGFloat = 520
    static let windowWidth: CGFloat = 480
    static let windowHeight: CGFloat = 680
    static let cornerRadius: CGFloat = 12
    static let cardCornerRadius: CGFloat = 14
    static let buttonCornerRadius: CGFloat = 10
    static let smallCornerRadius: CGFloat = 8
    static let cardPadding: CGFloat = 12
    static let pagePadding: CGFloat = 16
    static let cardSpacing: CGFloat = 8
    static let tabBarHeight: CGFloat = 52

    // MARK: - Fonts
    static let titleFont = Font.system(size: 16, weight: .bold, design: .rounded)
    static let headlineFont = Font.system(size: 14, weight: .semibold, design: .rounded)
    static let bodyFont = Font.system(size: 13, weight: .regular, design: .rounded)
    static let captionFont = Font.system(size: 11, weight: .regular, design: .rounded)
    static let statNumberFont = Font.system(size: 28, weight: .bold, design: .rounded)
    static let statLabelFont = Font.system(size: 12, weight: .medium, design: .rounded)
    static let monoFont = Font.system(size: 14, weight: .regular, design: .monospaced)
    static let smallFont = Font.system(size: 10, weight: .medium, design: .rounded)

    // MARK: - Shadows
    static func cardShadow(_ colorScheme: ColorScheme) -> Color {
        colorScheme == .dark
            ? Color.black.opacity(0.3)
            : purple.opacity(0.08)
    }

    // MARK: - Gradients
    static let purpleGradient = LinearGradient(
        colors: [purple, purpleLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let softGradient = LinearGradient(
        colors: [purpleSoft.opacity(0.6), purpleUltraLight],
        startPoint: .top,
        endPoint: .bottom
    )
}

// MARK: - View Modifiers

struct SoftCardModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme

    func body(content: Content) -> some View {
        content
            .padding(AppTheme.cardPadding)
            .background(AppTheme.cardBackground(colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
            .shadow(color: AppTheme.cardShadow(colorScheme), radius: 4, x: 0, y: 2)
    }
}

struct PurpleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTheme.bodyFont.weight(.medium))
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius, style: .continuous)
                    .fill(AppTheme.purpleGradient)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct SoftIconButtonStyle: ButtonStyle {
    var color: Color = .primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(color)
            .frame(width: 30, height: 30)
            .background(
                Circle()
                    .fill(configuration.isPressed ? color.opacity(0.15) : Color.clear)
            )
            .contentShape(Circle())
            .scaleEffect(configuration.isPressed ? 0.88 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

extension View {
    func softCard() -> some View {
        modifier(SoftCardModifier())
    }
}

// MARK: - KeyCap Style
struct KeyCapView: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color.primary.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(Color.primary.opacity(0.12), lineWidth: 1)
            )
    }
}
