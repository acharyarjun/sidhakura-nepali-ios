import Foundation

enum NepaliFormatter {
    static func groupNepali(_ wholeRupees: Int64) -> String {
        let isNegative = wholeRupees < 0
        let digits = String(abs(wholeRupees))
        if digits.count <= 3 {
            return isNegative ? "-\(digits)" : digits
        }
        let lastThree = String(digits.suffix(3))
        var rest = String(digits.dropLast(3))
        var groups: [String] = []
        while !rest.isEmpty {
            let take = min(2, rest.count)
            groups.insert(String(rest.suffix(take)), at: 0)
            rest = String(rest.dropLast(take))
        }
        let joined = groups.joined(separator: ",") + "," + lastThree
        return isNegative ? "-\(joined)" : joined
    }

    static func formatCurrency(_ amountPaisa: Int64, language: AppLanguage, showSign: Bool = false) -> String {
        let isNegative = amountPaisa < 0
        let absPaisa = abs(amountPaisa)
        let whole = absPaisa / 100
        let frac = absPaisa % 100
        let grouped = groupNepali(whole)
        let numeric = frac == 0 ? grouped : String(format: "%@.%02lld", grouped, frac)
        let prefix = language == .nepali ? "रु." : "Rs."
        let sign: String
        if isNegative {
            sign = "-"
        } else if showSign && amountPaisa > 0 {
            sign = "+"
        } else {
            sign = ""
        }
        return "\(sign)\(prefix) \(numeric)"
    }

    static func parseRupeesToPaisa(_ raw: String) -> Int64? {
        let devanagariMap: [Character: Character] = [
            "०": "0", "१": "1", "२": "2", "३": "3", "४": "4",
            "५": "5", "६": "6", "७": "7", "८": "8", "९": "9"
        ]
        let normalized = String(raw.trimmingCharacters(in: .whitespacesAndNewlines).map { devanagariMap[$0] ?? $0 })
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
        guard let val = Double(normalized), val > 0, val <= 999_999_999 else {
            return nil
        }
        return Int64((val * 100.0).rounded())
    }

    static func formatDateTime(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "dd MMM yyyy, h:mm a"
        return fmt.string(from: date)
    }
}
