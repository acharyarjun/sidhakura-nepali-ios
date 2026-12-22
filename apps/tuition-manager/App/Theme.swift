import SwiftUI

enum Theme {
    static let indigo = Color(red: 0.263, green: 0.220, blue: 0.792)
    static let indigoLight = Color(red: 0.388, green: 0.400, blue: 0.945)
    static let teal = Color(red: 0.051, green: 0.580, blue: 0.533)
    static let green = Color(red: 0.020, green: 0.588, blue: 0.412)
    static let amber = Color(red: 0.851, green: 0.467, blue: 0.024)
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
                Text(s).font(.caption2).foregroundColor(.white.opacity(0.85)).lineLimit(1).minimumScaleFactor(0.7)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18).fill(color))
    }
}

struct AvatarView: View {
    let name: String
    var color: Color = Theme.indigo
    var body: some View {
        ZStack {
            Circle().fill(color.opacity(0.15))
            Text(String(name.trimmingCharacters(in: .whitespaces).prefix(1))).font(.headline).foregroundColor(color)
        }
        .frame(width: 42, height: 42)
    }
}

struct StatusChip: View {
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

/// UIKit share sheet wrapper (iOS 16 compatible).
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

enum ReceiptPDF {
    static func make(payment: FeePayment, student: Student, batchName: String, pending: Int64, institute: InstituteProfile, lang: AppLanguage) -> URL? {
        let page = CGRect(x: 0, y: 0, width: 420, height: 595)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("receipt_\(payment.receiptNo).pdf")
        let renderer = UIGraphicsPDFRenderer(bounds: page)
        let ne = lang == .nepali
        do {
            try renderer.writePDF(to: url) { ctx in
                ctx.beginPage()
                let accent = UIColor(red: 0.263, green: 0.220, blue: 0.792, alpha: 1)
                accent.setFill()
                ctx.cgContext.fill(CGRect(x: 0, y: 0, width: 420, height: 92))
                func draw(_ text: String, _ x: CGFloat, _ y: CGFloat, size: CGFloat, bold: Bool = false, color: UIColor = .black) {
                    let font = bold ? UIFont.boldSystemFont(ofSize: size) : UIFont.systemFont(ofSize: size)
                    (text as NSString).draw(at: CGPoint(x: x, y: y), withAttributes: [.font: font, .foregroundColor: color])
                }
                draw(institute.name, 28, 22, size: 20, bold: true, color: .white)
                let sub = [institute.address, institute.phone].filter { !$0.isEmpty }.joined(separator: " • ")
                draw(sub, 28, 48, size: 11, color: UIColor(white: 0.92, alpha: 1))
                draw(ne ? "शुल्क रसिद / FEE RECEIPT" : "FEE RECEIPT / शुल्क रसिद", 28, 66, size: 11, color: UIColor(white: 0.92, alpha: 1))

                var y: CGFloat = 112
                func row(_ l: String, _ v: String) {
                    draw(l, 28, y, size: 11, color: .darkGray)
                    draw(v, 180, y, size: 13, bold: true)
                    y += 18
                    UIColor(white: 0.9, alpha: 1).setFill()
                    ctx.cgContext.fill(CGRect(x: 28, y: y, width: 364, height: 1))
                    y += 12
                }
                row(ne ? "रसिद नं. / Receipt No." : "Receipt No.", payment.receiptNo)
                row(ne ? "मिति / Date" : "Date", NepaliCalendar.formatAd(epochDay: payment.paidEpochDay) + " / " + NepaliCalendar.formatBs(epochDay: payment.paidEpochDay, .english))
                row(ne ? "विद्यार्थी / Student" : "Student", student.name)
                if !student.guardianName.isEmpty { row(ne ? "अभिभावक / Guardian" : "Guardian", student.guardianName) }
                row(ne ? "ब्याच / Batch" : "Batch", batchName)
                row(ne ? "शुल्क महिना / Fee Month" : "Fee Month", NepaliCalendar.formatMonthIndex(payment.bsMonthIndex, lang))
                row(ne ? "भुक्तानी माध्यम / Method" : "Payment Method", TuitionMath.methodLabel(payment.method, lang))
                if !payment.note.isEmpty { row(ne ? "टिप्पणी / Note" : "Note", String(payment.note.prefix(30))) }

                let box = UIBezierPath(roundedRect: CGRect(x: 28, y: y, width: 364, height: 64), cornerRadius: 10)
                UIColor(red: 0.933, green: 0.949, blue: 1, alpha: 1).setFill()
                box.fill()
                draw(ne ? "प्राप्त रकम / Amount Received" : "Amount Received", 44, y + 8, size: 12, color: accent)
                draw(NepaliNumberFormatter.currency(payment.amountPaisa, lang), 44, y + 28, size: 24, bold: true, color: accent)
                y += 92
                if pending > 0 {
                    draw((ne ? "हालसम्म बाँकी शुल्क: " : "Total pending dues: ") + NepaliNumberFormatter.currency(pending, lang), 28, y, size: 13, bold: true, color: UIColor(red: 0.72, green: 0.11, blue: 0.11, alpha: 1))
                } else {
                    draw(ne ? "सबै शुल्क तिरेको ✓" : "All fees paid ✓", 28, y, size: 13, bold: true, color: UIColor(red: 0.02, green: 0.47, blue: 0.34, alpha: 1))
                }
                y += 70
                UIColor(white: 0.85, alpha: 1).setFill()
                ctx.cgContext.fill(CGRect(x: 250, y: y, width: 142, height: 1))
                draw(ne ? "शिक्षक / संचालकको हस्ताक्षर" : "Teacher / Authorised Signature", 245, y + 6, size: 10, color: .gray)
                draw("Tuition Class Manager • Sidhakura Media Network Pvt. Ltd.", 28, 560, size: 9, color: .lightGray)
            }
            return url
        } catch {
            return nil
        }
    }
}
