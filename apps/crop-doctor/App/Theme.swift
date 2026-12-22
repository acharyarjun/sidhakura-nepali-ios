import SwiftUI

enum CDTheme {
    static let green = Color(red: 0.106, green: 0.369, blue: 0.125)
    static let leaf = Color(red: 0.180, green: 0.490, blue: 0.196)
    static let brown = Color(red: 0.475, green: 0.333, blue: 0.282)
    static let gold = Color(red: 0.851, green: 0.467, blue: 0.024)
    static let red = Color(red: 0.776, green: 0.157, blue: 0.157)
    static let cardBg = Color(.secondarySystemGroupedBackground)

    static func severityColor(_ s: String) -> Color {
        switch s {
        case "high": return red
        case "medium": return gold
        default: return leaf
        }
    }
}

struct Pill: View {
    let text: String
    let color: Color
    var body: some View {
        Text(text)
            .font(.caption).fontWeight(.semibold)
            .lineLimit(1)
            .padding(.horizontal, 8).padding(.vertical, 3)
            .background(color.opacity(0.14))
            .foregroundColor(color)
            .clipShape(Capsule())
    }
}

struct CardBox<Content: View>: View {
    let title: String
    var tint: Color = CDTheme.green
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline).foregroundColor(tint)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(CDTheme.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct BulletList: View {
    let items: [String]
    var numbered: Bool = false
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            ForEach(Array(items.enumerated()), id: \.offset) { i, s in
                HStack(alignment: .top, spacing: 6) {
                    Text(numbered ? "\(i + 1)." : "•").fontWeight(.bold).foregroundColor(CDTheme.green)
                    Text(s).font(.subheadline).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

struct ChipItem: Hashable {
    let id: String
    let label: String
}

/// Simple wrapping chip row (iOS 16 compatible, no Layout protocol needed).
struct ChipFlow: View {
    let items: [ChipItem]
    let selected: Set<String>
    let onTap: (String) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(items, id: \.id) { item in
                    chip(item)
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func chip(_ item: ChipItem) -> some View {
        let isSel = selected.contains(item.id)
        return Button(action: { onTap(item.id) }) {
            Text(item.label)
                .font(.subheadline)
                .padding(.horizontal, 12).padding(.vertical, 7)
                .background(isSel ? CDTheme.green : Color(.tertiarySystemFill))
                .foregroundColor(isSel ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct ProblemRowView: View {
    @EnvironmentObject var store: AppStore
    let problem: Problem
    var trailing: String? = nil

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Text(store.cropEmoji(problem.crop)).font(.largeTitle)
            VStack(alignment: .leading, spacing: 3) {
                Text(problem.name(store.lang)).font(.subheadline).fontWeight(.semibold).foregroundColor(.primary)
                Text(problem.scientific).font(.caption).italic().foregroundColor(.secondary).lineLimit(1)
                HStack(spacing: 5) {
                    Pill(text: store.cropName(problem.crop), color: CDTheme.green)
                    Pill(text: store.typeName(problem.type), color: CDTheme.brown)
                    Pill(text: severityLabel(problem.severity), color: CDTheme.severityColor(problem.severity))
                }
            }
            Spacer(minLength: 4)
            if let t = trailing {
                Text(t).font(.headline).fontWeight(.bold).foregroundColor(CDTheme.green)
            }
        }
        .padding(.vertical, 6)
    }

    private func severityLabel(_ s: String) -> String {
        switch s {
        case "high": return store.t("उच्च जोखिम", "High severity")
        case "medium": return store.t("मध्यम", "Medium")
        default: return store.t("कम", "Low")
        }
    }
}

enum AdConfig {
    // LIVE Sidhakura AdMob (pub-2333443235812507) for Crop Doctor Photo Guide iOS.
    // Used by BannerAdView.swift (banner) and Info.plist GADApplicationIdentifier (app ID).
    static let appId = "ca-app-pub-2333443235812507~7435914416"
    static let bannerId = "ca-app-pub-2333443235812507/9074776636"
}
