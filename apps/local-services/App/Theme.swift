import SwiftUI
import UIKit

enum LSTheme {
    static let blue = Color(red: 0.051, green: 0.278, blue: 0.631)
    static let orange = Color(red: 0.937, green: 0.424, blue: 0.0)
    static let green = Color(red: 0.180, green: 0.490, blue: 0.196)
    static let red = Color(red: 0.776, green: 0.157, blue: 0.157)
    static let cardBg = Color(.secondarySystemGroupedBackground)
    static let groupedBg = Color(.systemGroupedBackground)

    static func hex(_ s: String) -> Color {
        var h = s.trimmingCharacters(in: .whitespaces)
        if h.hasPrefix("#") { h.removeFirst() }
        guard let v = UInt64(h, radix: 16), h.count == 6 else { return blue }
        return Color(red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255, blue: Double(v & 0xFF) / 255)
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
    var tint: Color = LSTheme.blue
    var background: Color = LSTheme.cardBg
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !title.isEmpty { Text(title).font(.headline).foregroundColor(tint) }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(background)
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
                    Text(numbered ? "\(i + 1)." : "•").fontWeight(.bold).foregroundColor(LSTheme.blue)
                    Text(s).font(.subheadline).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

struct CityMenu: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        Menu {
            ForEach(store.cities) { c in
                Button(action: { store.cityId = c.id }) {
                    if c.id == store.cityId { Label(c.name(store.lang), systemImage: "checkmark") } else { Text(c.name(store.lang)) }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "mappin.circle.fill")
                Text(store.city.name(store.lang))
                Image(systemName: "chevron.down").font(.caption2)
            }
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(LSTheme.blue.opacity(0.12))
            .clipShape(Capsule())
        }
        .accessibilityIdentifier("city_menu")
    }
}

struct CategoryChips: View {
    @EnvironmentObject var store: AppStore
    @Binding var selected: String?
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                chip(id: nil, label: store.t("सबै", "All"))
                ForEach(store.categories) { c in
                    chip(id: c.id, label: c.emoji + " " + c.name(store.lang))
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func chip(id: String?, label: String) -> some View {
        let isSel = selected == id
        return Button(action: { selected = (selected == id && id != nil) ? nil : id }) {
            Text(label)
                .font(.subheadline)
                .padding(.horizontal, 12).padding(.vertical, 7)
                .background(isSel ? LSTheme.blue : Color(.tertiarySystemFill))
                .foregroundColor(isSel ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct RateRowView: View {
    @EnvironmentObject var store: AppStore
    let rate: RateCard
    var body: some View {
        let cat = store.category(rate.category)
        let (lo, hi) = RateMath.cityRange(rate, store.city)
        HStack(spacing: 10) {
            Text(cat?.emoji ?? "🔧").font(.largeTitle)
            VStack(alignment: .leading, spacing: 3) {
                Text(rate.name(store.lang)).font(.subheadline).fontWeight(.semibold).foregroundColor(.primary)
                Text(rate.unit(store.lang) + " • " + rate.time(store.lang)).font(.caption).foregroundColor(.secondary)
                Text(Npr.range(lo, hi, store.lang)).font(.subheadline).fontWeight(.bold).foregroundColor(LSTheme.blue)
            }
            Spacer(minLength: 4)
            Image(systemName: "chevron.right").font(.caption).foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

/// Readable content width on iPad.
struct ReadableWidth: ViewModifier {
    func body(content: Content) -> some View {
        content.frame(maxWidth: 820).frame(maxWidth: .infinity)
    }
}

enum ContactActions {
    static func digits(_ n: String) -> String { n.filter { $0.isNumber || $0 == "+" } }

    static func intl(_ n: String) -> String {
        var d = n.filter { $0.isNumber }
        if d.hasPrefix("977") { return d }
        if d.hasPrefix("0") { d.removeFirst() }
        return (d.count == 10 && d.hasPrefix("9")) ? "977" + d : d
    }

    static func open(_ s: String) {
        guard let url = URL(string: s) else { return }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }

    static func call(_ n: String) { let d = digits(n); if !d.isEmpty { open("tel://" + d) } }
    static func sms(_ n: String, body: String = "") {
        let enc = body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        open("sms:" + digits(n) + (body.isEmpty ? "" : "&body=" + enc))
    }
    static func whatsapp(_ n: String, body: String) {
        let enc = body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let d = intl(n)
        open(d.isEmpty ? "https://wa.me/?text=" + enc : "https://wa.me/" + d + "?text=" + enc)
    }
    static func viber(body: String) {
        let enc = body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        open("viber://forward?text=" + enc)
    }
}

/// Share sheet (iOS 16 compatible).
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct ShareItem: Identifiable {
    let id = UUID()
    let items: [Any]
}
