import SwiftUI

enum AppTheme {
    static let navyDeep = Color(red: 15/255, green: 37/255, blue: 64/255)
    static let navyMid = Color(red: 27/255, green: 59/255, blue: 111/255)
    static let emerald = Color(red: 13/255, green: 148/255, blue: 136/255)
    static let emeraldBright = Color(red: 16/255, green: 185/255, blue: 129/255)
    static let gold = Color(red: 245/255, green: 158/255, blue: 11/255)
    static let coral = Color(red: 239/255, green: 68/255, blue: 68/255)
    static let surface = Color(.secondarySystemGroupedBackground)
    static let canvas = Color(.systemGroupedBackground)

    static let heroGradient = LinearGradient(
        colors: [navyDeep, navyMid, emerald.opacity(0.9)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func color(for hex: String) -> Color {
        switch hex {
        case "navy": return navyMid
        case "emerald": return emerald
        case "indigo": return Color(red: 79/255, green: 70/255, blue: 229/255)
        case "amber": return Color(red: 217/255, green: 119/255, blue: 6/255)
        case "rose": return Color(red: 225/255, green: 29/255, blue: 72/255)
        case "teal": return Color(red: 15/255, green: 118/255, blue: 110/255)
        default: return emerald
        }
    }
}

struct MasteryRing: View {
    let progress: Double
    let color: Color
    var lineWidth: CGFloat = 7
    var size: CGFloat = 58
    var label: String? = nil

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.16), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.45), value: progress)
            Text(label ?? "\(Int((progress * 100).rounded()))%")
                .font(.system(size: size * 0.24, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
        }
        .frame(width: size, height: size)
    }
}

struct AcademicCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .background(AppTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
}
