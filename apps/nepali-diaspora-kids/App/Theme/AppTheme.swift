import SwiftUI

enum AppTheme {
    static let creamBackground = Color(red: 1.0, green: 0.973, blue: 0.933)
    static let cardBackground = Color.white
    static let saffron = Color(red: 0.91, green: 0.365, blue: 0.016)
    static let crimson = Color(red: 0.85, green: 0.16, blue: 0.25)
    static let marigold = Color(red: 0.98, green: 0.68, blue: 0.08)
    static let skyBlue = Color(red: 0.12, green: 0.56, blue: 0.88)
    static let emerald = Color(red: 0.14, green: 0.68, blue: 0.42)
    static let berry = Color(red: 0.62, green: 0.28, blue: 0.78)
    static let inkDark = Color(red: 0.16, green: 0.15, blue: 0.22)
    static let inkMuted = Color(red: 0.42, green: 0.41, blue: 0.48)

    static let palette: [Color] = [
        saffron,
        skyBlue,
        emerald,
        berry,
        crimson,
        Color(red: 0.86, green: 0.48, blue: 0.06)
    ]

    static func color(at index: Int) -> Color {
        palette[abs(index) % palette.count]
    }
}

struct KidCardStyle: ViewModifier {
    var borderColor: Color = Color.black.opacity(0.06)
    var cornerRadius: CGFloat = 22

    func body(content: Content) -> some View {
        content
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(borderColor, lineWidth: 1.5)
            )
            .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func kidCard(borderColor: Color = Color.black.opacity(0.06), cornerRadius: CGFloat = 22) -> some View {
        modifier(KidCardStyle(borderColor: borderColor, cornerRadius: cornerRadius))
    }
}
