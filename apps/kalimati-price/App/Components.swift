import SwiftUI

enum KPTheme {
    static let green = Color(red: 0.106, green: 0.498, blue: 0.231)
    static let orange = Color(red: 0.961, green: 0.486, blue: 0.0)
    static let red = Color(red: 0.827, green: 0.184, blue: 0.184)
    static let gold = Color(red: 0.961, green: 0.651, blue: 0.137)
    static let cardBg = Color(.secondarySystemGroupedBackground)
    static let screenBg = Color(.systemGroupedBackground)
}

func trendColor(_ pct: Double) -> Color {
    if pct > 0.05 { return KPTheme.red }
    if pct < -0.05 { return KPTheme.green }
    return .secondary
}

struct Sparkline: View {
    let values: [Double]
    let color: Color
    var lineWidth: CGFloat = 2
    var fill: Bool = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            if values.count < 2 {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h / 2))
                    p.addLine(to: CGPoint(x: w, y: h / 2))
                }.stroke(color.opacity(0.5), lineWidth: lineWidth)
            } else {
                let minV = values.min() ?? 0
                let maxV = values.max() ?? 1
                let range = maxV - minV > 0.0001 ? maxV - minV : 1
                let pad = lineWidth * 2
                let pts: [CGPoint] = values.enumerated().map { i, v in
                    CGPoint(x: w * CGFloat(i) / CGFloat(values.count - 1),
                            y: pad + (h - pad * 2) - CGFloat((v - minV) / range) * (h - pad * 2))
                }
                ZStack {
                    if fill {
                        Path { p in
                            p.move(to: CGPoint(x: 0, y: h))
                            pts.forEach { p.addLine(to: $0) }
                            p.addLine(to: CGPoint(x: w, y: h))
                            p.closeSubpath()
                        }.fill(color.opacity(0.15))
                    }
                    Path { p in
                        p.move(to: pts[0])
                        pts.dropFirst().forEach { p.addLine(to: $0) }
                    }.stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
                    if let last = pts.last {
                        Circle().fill(color).frame(width: lineWidth * 3, height: lineWidth * 3).position(last)
                    }
                }
            }
        }
    }
}

struct TrendBadge: View {
    let pct: Double
    let lang: AppLanguage
    var body: some View {
        let arrow = pct > 0.05 ? "▲" : (pct < -0.05 ? "▼" : "＝")
        Text("\(arrow) \(PriceLogic.formatPct(pct, lang))")
            .font(.caption2.weight(.semibold))
            .foregroundColor(trendColor(pct))
            .padding(.horizontal, 6).padding(.vertical, 2)
            .background(trendColor(pct).opacity(0.12))
            .cornerRadius(8)
    }
}

struct SeasonBadge: View {
    let item: Commodity
    let lang: AppLanguage
    var body: some View {
        let ne = lang == .ne
        let label: String = item.yearRound ? (ne ? "बाह्रैमास" : "Year-round") : (item.inSeason ? (ne ? "सिजनल" : "In season") : (ne ? "बेमौसमी" : "Off-season"))
        let color: Color = (item.yearRound || item.inSeason) ? KPTheme.green : KPTheme.orange
        Text(label)
            .font(.caption2.weight(.medium))
            .foregroundColor(color)
            .padding(.horizontal, 6).padding(.vertical, 2)
            .background(color.opacity(0.12))
            .cornerRadius(8)
    }
}

struct CategoryAvatar: View {
    let item: Commodity
    var size: CGFloat = 42
    var body: some View {
        ZStack {
            Circle().fill(KPTheme.green.opacity(0.15))
            Text(item.category.emoji).font(.system(size: size * 0.5))
        }.frame(width: size, height: size)
    }
}

struct CommodityRow: View {
    @EnvironmentObject var store: AppStore
    let item: Commodity
    var onAdd: (() -> Void)? = nil

    var body: some View {
        let lang = store.language
        let ne = lang == .ne
        let fav = store.favorites.contains(item.id)
        HStack(spacing: 10) {
            CategoryAvatar(item: item)
            VStack(alignment: .leading, spacing: 3) {
                Text(item.name(lang)).font(.subheadline.weight(.semibold)).lineLimit(2)
                Text("\(ne ? item.nameEn : item.nameNe) · \(item.unit.label(lang))")
                    .font(.caption).foregroundColor(.secondary).lineLimit(1)
                HStack(spacing: 6) {
                    TrendBadge(pct: item.trendPct, lang: lang)
                    SeasonBadge(item: item, lang: lang)
                }
            }
            Spacer(minLength: 4)
            Sparkline(values: item.history, color: trendColor(item.trendPct) == .secondary ? KPTheme.green : trendColor(item.trendPct))
                .frame(width: 48, height: 26)
            VStack(alignment: .trailing, spacing: 2) {
                Text(PriceLogic.formatNpr(PriceLogic.effectivePrice(item, store.priceMode, store.margin), lang))
                    .font(.subheadline.weight(.bold)).foregroundColor(KPTheme.green)
                Text(store.priceMode == .retail ? (ne ? "अनुमानित खुद्रा" : "est. retail")
                     : "\(PriceLogic.formatAmount(item.min, lang))–\(PriceLogic.formatAmount(item.max, lang))")
                    .font(.caption2).foregroundColor(.secondary)
            }
            VStack(spacing: 6) {
                Button {
                    store.toggleFavorite(item.id)
                } label: {
                    Image(systemName: fav ? "star.fill" : "star")
                        .foregroundColor(fav ? KPTheme.gold : .secondary)
                        .frame(width: 30, height: 26)
                }
                .buttonStyle(.borderless)
                .accessibilityIdentifier("fav_\(item.id)")
                Button {
                    if let add = onAdd { add() } else { store.addToBasket(item.id, 1) }
                } label: {
                    Image(systemName: "cart.badge.plus")
                        .foregroundColor(KPTheme.green)
                        .frame(width: 30, height: 26)
                }
                .buttonStyle(.borderless)
                .accessibilityIdentifier("cart_\(item.id)")
            }
        }
        .padding(.vertical, 6)
    }
}

struct ChipButton: View {
    let title: String
    let selected: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.footnote.weight(selected ? .semibold : .regular))
                .padding(.horizontal, 12).padding(.vertical, 7)
                .background(selected ? KPTheme.green : Color(.tertiarySystemFill))
                .foregroundColor(selected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct CardBox<Content: View>: View {
    var bg: Color = KPTheme.cardBg
    @ViewBuilder var content: () -> Content
    var body: some View {
        content()
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(bg)
            .cornerRadius(16)
    }
}

struct LanguageButton: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        Button(store.language == .ne ? "EN" : "नेपाली") { store.toggleLanguage() }
            .font(.subheadline.weight(.bold))
            .accessibilityIdentifier("lang_toggle")
    }
}

/// Adaptive container: caps content width on iPad so lists stay readable.
struct ReadableWidth: ViewModifier {
    @Environment(\.horizontalSizeClass) private var sizeClass
    func body(content: Content) -> some View {
        HStack(spacing: 0) {
            Spacer(minLength: 0)
            content.frame(maxWidth: sizeClass == .regular ? 820 : .infinity)
            Spacer(minLength: 0)
        }
    }
}

extension View {
    func readableWidth() -> some View { modifier(ReadableWidth()) }
}
