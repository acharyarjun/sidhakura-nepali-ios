import SwiftUI
import UIKit

enum Theme {
    static let crimson = Color(red: 0.624, green: 0.071, blue: 0.224)
    static let crimsonDeep = Color(red: 0.420, green: 0.059, blue: 0.165)
    static let rose = Color(red: 0.745, green: 0.094, blue: 0.365)
    static let marigold = Color(red: 0.961, green: 0.620, blue: 0.043)
    static let marigoldDeep = Color(red: 0.851, green: 0.467, blue: 0.024)
    static let emerald = Color(red: 0.016, green: 0.471, blue: 0.341)
    static let indigo = Color(red: 0.310, green: 0.275, blue: 0.898)
    static let red = Color(red: 0.863, green: 0.149, blue: 0.149)
    static let bg = Color(UIColor.systemGroupedBackground)
    static let card = Color(UIColor.secondarySystemGroupedBackground)
}

struct StatCard: View {
    let label: String
    let value: String
    let color: Color
    var sub: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.caption).fontWeight(.medium).foregroundColor(.white.opacity(0.9)).lineLimit(1).minimumScaleFactor(0.7)
            Text(value).font(.title3).fontWeight(.bold).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.6)
            if let s = sub {
                Text(s).font(.caption2).foregroundColor(.white.opacity(0.85)).lineLimit(1)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18).fill(color))
    }
}

struct Chip: View {
    let text: String
    let color: Color
    var body: some View {
        Text(text)
            .font(.caption).fontWeight(.semibold)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(Capsule().fill(color.opacity(0.14)))
            .foregroundColor(color)
    }
}

struct ProgressLine: View {
    let fraction: Double
    let color: Color
    var track: Color? = nil
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(track ?? color.opacity(0.15))
                Capsule().fill(color).frame(width: max(0, geo.size.width * CGFloat(min(1, max(0, fraction)))))
            }
        }
        .frame(height: 10)
    }
}

struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 16).fill(Theme.card))
    }
}

extension View {
    func cardStyle() -> some View { modifier(CardBackground()) }
}

/// Horizontal chip selector.
struct ChipPicker: View {
    let options: [(String, String)]
    @Binding var selection: String
    var onChange: ((String) -> Void)? = nil

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(options, id: \.0) { opt in
                    Button {
                        selection = opt.0
                        onChange?(opt.0)
                    } label: {
                        Text(opt.1)
                            .font(.subheadline).fontWeight(selection == opt.0 ? .bold : .regular)
                            .padding(.horizontal, 12).padding(.vertical, 7)
                            .background(Capsule().fill(selection == opt.0 ? Theme.crimson : Theme.crimson.opacity(0.08)))
                            .foregroundColor(selection == opt.0 ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)
        }
    }
}

/// UIKit share sheet wrapper (iOS 16 compatible, iPad popover safe).
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let vc = UIActivityViewController(activityItems: items, applicationActivities: nil)
        if let pop = vc.popoverPresentationController {
            pop.sourceView = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }.flatMap { $0.windows }.first { $0.isKeyWindow }
            pop.sourceRect = CGRect(x: UIScreen.main.bounds.midX, y: UIScreen.main.bounds.midY, width: 0, height: 0)
            pop.permittedArrowDirections = []
        }
        return vc
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct ShareItem: Identifiable {
    let id = UUID()
    let items: [Any]
}
