import SwiftUI

enum AppTheme {
    static let navy = Color(red: 11/255, green: 41/255, blue: 66/255)
    static let darkNavy = Color(red: 7/255, green: 28/255, blue: 46/255)
    static let gold = Color(red: 228/255, green: 168/255, blue: 41/255)
    static let teal = Color(red: 14/255, green: 124/255, blue: 123/255)
    static let background = Color(red: 243/255, green: 246/255, blue: 250/255)
    static let surface = Color.white
    static let textPrimary = Color(red: 16/255, green: 36/255, blue: 54/255)
    static let textSecondary = Color(red: 92/255, green: 109/255, blue: 126/255)
    static let success = Color(red: 22/255, green: 145/255, blue: 86/255)
    static let danger = Color(red: 204/255, green: 51/255, blue: 63/255)
    static let border = Color(red: 223/255, green: 230/255, blue: 238/255)
}

struct AppCardModifier: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(AppTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(AppTheme.border.opacity(0.8), lineWidth: 1)
            )
            .shadow(color: AppTheme.navy.opacity(0.05), radius: 8, x: 0, y: 3)
    }
}

extension View {
    func appCard(padding: CGFloat = 16) -> some View {
        modifier(AppCardModifier(padding: padding))
    }

    func adaptiveContentWidth() -> some View {
        frame(maxWidth: 860)
            .frame(maxWidth: .infinity)
    }
}
