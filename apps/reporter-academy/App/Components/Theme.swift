import SwiftUI

enum AcademyTheme {
    static let crimson = Color(red: 185/255, green: 28/255, blue: 28/255)
    static let deepCrimson = Color(red: 127/255, green: 29/255, blue: 29/255)
    static let slateNavy = Color(red: 15/255, green: 23/255, blue: 42/255)
    static let slateDark = Color(red: 30/255, green: 41/255, blue: 59/255)
    static let slateMuted = Color(red: 71/255, green: 85/255, blue: 105/255)
    static let surface = Color(red: 248/255, green: 250/255, blue: 252/255)
    static let cardBorder = Color(red: 226/255, green: 232/255, blue: 240/255)
    static let success = Color(red: 21/255, green: 128/255, blue: 61/255)
    static let amber = Color(red: 180/255, green: 83/255, blue: 9/255)

    static let heroGradient = LinearGradient(
        colors: [slateNavy, deepCrimson],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func moduleAccent(_ name: String) -> Color {
        switch name {
        case "crimson": return crimson
        case "navy": return Color(red: 30/255, green: 58/255, blue: 138/255)
        case "teal": return Color(red: 15/255, green: 118/255, blue: 110/255)
        case "amber": return amber
        case "purple": return Color(red: 109/255, green: 40/255, blue: 217/255)
        case "emerald": return success
        default: return crimson
        }
    }
}

struct AcademyCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(AcademyTheme.cardBorder, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
}

struct LanguagePickerPill: View {
    @EnvironmentObject var store: AcademyStore

    var body: some View {
        Menu {
            ForEach(LanguageMode.allCases) { mode in
                Button {
                    store.languageMode = mode
                } label: {
                    if store.languageMode == mode {
                        Label(mode.shortLabel, systemImage: "checkmark")
                    } else {
                        Text(mode.shortLabel)
                    }
                }
            }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: "globe")
                    .font(.caption.weight(.semibold))
                Text(store.languageMode.shortLabel)
                    .font(.caption.weight(.semibold))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(AcademyTheme.crimson.opacity(0.12))
            .foregroundStyle(AcademyTheme.crimson)
            .clipShape(Capsule())
        }
        .accessibilityIdentifier("languagePickerButton")
    }
}
