import SwiftUI

enum AppTheme {
    static let navy = Color(red: 15/255, green: 23/255, blue: 42/255)          // #0F172A
    static let navySurface = Color(red: 30/255, green: 41/255, blue: 59/255)   // #1E293B
    static let emerald = Color(red: 15/255, green: 118/255, blue: 110/255)     // #0F766E
    static let emeraldBright = Color(red: 16/255, green: 185/255, blue: 129/255)
    static let pageBg = Color(red: 244/255, green: 247/255, blue: 249/255)
    static let cardBg = Color.white
    static let border = Color(red: 226/255, green: 232/255, blue: 240/255)
    static let danger = Color(red: 220/255, green: 38/255, blue: 38/255)
    static let warning = Color(red: 217/255, green: 119/255, blue: 6/255)
    static let safe = Color(red: 21/255, green: 128/255, blue: 61/255)

    static func riskColor(_ risk: ContractRiskLevel) -> Color {
        switch risk {
        case .safe: return safe
        case .caution: return warning
        case .highRisk: return danger
        }
    }

    static func severityColor(_ severity: RedFlagSeverity) -> Color {
        switch severity {
        case .critical: return danger
        case .warning: return warning
        case .info: return emerald
        }
    }
}

struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(AppTheme.cardBg)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(AppTheme.border, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.03), radius: 6, x: 0, y: 2)
    }
}

extension View {
    func appCard() -> some View {
        modifier(CardModifier())
    }
}

enum NumberFmt {
    static func npr(_ value: Double) -> String {
        let rounded = Int(value.rounded())
        return "NPR \(rounded.formatted())"
    }

    static func local(_ value: Double, currency: DestinationCurrency) -> String {
        let rounded = Int(value.rounded())
        return "\(rounded.formatted()) \(currency.rawValue)"
    }
}
