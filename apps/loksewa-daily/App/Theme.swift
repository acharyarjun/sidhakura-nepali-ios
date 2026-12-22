import SwiftUI

enum Theme {
    static let crimson = Color(red: 0.62, green: 0.10, blue: 0.15)
    static let deepCrimson = Color(red: 0.43, green: 0.06, blue: 0.10)
    static let gold = Color(red: 0.83, green: 0.61, blue: 0.15)
    static let softGold = Color(red: 0.99, green: 0.95, blue: 0.86)
    static let warmBg = Color(UIColor.systemGroupedBackground)
    static let cardBg = Color(UIColor.secondarySystemGroupedBackground)
    static let success = Color(red: 0.11, green: 0.55, blue: 0.30)
    static let danger = Color(red: 0.78, green: 0.16, blue: 0.16)

    static let heroGradient = LinearGradient(
        colors: [deepCrimson, crimson],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

struct PSCBadge: View {
    let text: String
    var color: Color = Theme.crimson

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.14))
            .foregroundColor(color)
            .clipShape(Capsule())
    }
}
