import SwiftUI

struct ToastView: View {
    let message: String

    var body: some View {
        Text(message)
            .font(AppTheme.bodyFont)
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule(style: .continuous)
                    .fill(Color.black.opacity(0.8))
            )
    }
}
