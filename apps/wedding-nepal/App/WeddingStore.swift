import Foundation
import SwiftUI

struct LineStatus: Identifiable {
    var line: BudgetLine
    var spentPaisa: Int64
    var id: UUID { line.id }
    var remainingPaisa: Int64 { line.plannedPaisa - spentPaisa }
    var over: Bool { spentPaisa > line.plannedPaisa }
    var fraction: Double { line.plannedPaisa <= 0 ? (spentPaisa > 0 ? 1 : 0) : min(1, Double(spentPaisa) / Double(line.plannedPaisa)) }
}

struct BudgetSummary {
    var totalBudgetPaisa: Int64
    var plannedPaisa: Int64
    var spentPaisa: Int64
    var lines: [LineStatus]
    var remainingPaisa: Int64 { totalBudgetPaisa - spentPaisa }
    var usedFraction: Double { totalBudgetPaisa <= 0 ? 0 : min(1, Double(spentPaisa) / Double(totalBudgetPaisa)) }
    var overBudget: Bool { totalBudgetPaisa > 0 && spentPaisa > totalBudgetPaisa }
}

struct GuestStats {
    var families = 0
    var people = 0
    var brideSide = 0
    var groomSide = 0
    var invited = 0
    var confirmedPeople = 0
    var pending = 0
}

struct TaskRow: Identifiable {
    var task: ChecklistTask
    var title: String
    var daysBefore: Int?
    var id: String { task.id }
}

final class WeddingStore: ObservableObject {
    @Published var language: AppLanguage = .nepali { didSet { UserDefaults.standard.set(language.rawValue, forKey: "wn_lang") } }
    @Published var theme: ThemePreference = .system { didSet { UserDefaults.standard.set(theme.rawValue, forKey: "wn_theme") } }
    @Published var data = WeddingData()

    let categories: [VendorCategory] = ContentLoader.load("vendor_categories", as: [VendorCategory].self) ?? []
    let cities: [City] = ContentLoader.load("cities", as: [City].self) ?? []
    let templates: [BudgetTemplate] = ContentLoader.load("budget_templates", as: [BudgetTemplate].self) ?? []
    let rituals: RitualContent = ContentLoader.load("ritual_tasks", as: RitualContent.self) ?? RitualContent(stages: [], tasks: [])

    let isUITesting: Bool

    private var storageURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("wedding_nepal_v1.json")
    }

    init() {
        let args = ProcessInfo.processInfo.arguments
        isUITesting = args.contains("--uitesting")
        if let l = UserDefaults.standard.string(forKey: "wn_lang"), let p = AppLanguage(rawValue: l) { language = p }
        if let t = UserDefaults.standard.string(forKey: "wn_theme"), let p = ThemePreference(rawValue: t) { theme = p }
        if isUITesting || args.contains("--sample-data") {
            loadSample(persist: false)
        } else if !loadFromDisk() {
            if !UserDefaults.standard.bool(forKey: "wn_sample_initialized") { loadSample(persist: true) }
            else { ensureBuiltInTasks() }
        } else {
            ensureBuiltInTasks()
        }
    }

    // MARK: Lookups
    var lang: AppLanguage { language }
    var profile: WeddingProfile { data.profile }
    func category(_ id: String) -> VendorCategory? { categories.first { $0.id == id } }
    func categoryName(_ id: String) -> String { category(id).map { $0.emoji + " " + $0.name(language) } ?? id }
    func cityName(_ id: String) -> String { cities.first { $0.id == id }?.name(language) ?? id }

    var budget: BudgetSummary {
        let byLine = Dictionary(grouping: data.expenses, by: { $0.lineId })
        let statuses = data.budgetLines.sorted { $0.sortOrder < $1.sortOrder }.map { l in
            LineStatus(line: l, spentPaisa: (byLine[l.id] ?? []).reduce(Int64(0)) { $0 + $1.amountPaisa })
        }
        let planned = data.budgetLines.reduce(Int64(0)) { $0 + $1.plannedPaisa }
        let spent = data.expenses.reduce(Int64(0)) { $0 + $1.amountPaisa }
        return BudgetSummary(totalBudgetPaisa: data.totalBudgetPaisa > 0 ? data.totalBudgetPaisa : planned, plannedPaisa: planned, spentPaisa: spent, lines: statuses)
    }

    func taskRows() -> [TaskRow] {
        let byId = Dictionary(rituals.tasks.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        return data.tasks.compactMap { t -> TaskRow? in
            if t.custom {
                let title = language == .nepali ? (t.titleNe.isEmpty ? t.titleEn : t.titleNe) : (t.titleEn.isEmpty ? t.titleNe : t.titleEn)
                return TaskRow(task: t, title: title, daysBefore: nil)
            }
            guard let rt = byId[t.id] else { return nil }
            return TaskRow(task: t, title: language == .nepali ? rt.titleNe : rt.titleEn, daysBefore: rt.daysBefore)
        }
    }

    var guestStats: GuestStats {
        var s = GuestStats()
        s.families = data.guests.count
        for g in data.guests {
            s.people += g.headcount
            if g.side == GuestSide.bride { s.brideSide += g.headcount } else { s.groomSide += g.headcount }
            if g.invited { s.invited += 1 }
            if g.rsvp == Rsvp.yes { s.confirmedPeople += g.headcount }
            if g.rsvp == Rsvp.pending { s.pending += 1 }
        }
        return s
    }

    var advancePaid: Int64 { data.quotes.filter { $0.booked }.reduce(0) { $0 + $1.advancePaisa } }
    var balanceDue: Int64 { data.quotes.filter { $0.booked }.reduce(0) { $0 + $1.balancePaisa } }
    var daysToWedding: Int? { profile.weddingEpochDay < 0 ? nil : profile.weddingEpochDay - Fmt.todayEpochDay() }

    // MARK: Profile
    func saveProfile(_ p: WeddingProfile) { data.profile = p; persist() }
    func setCity(_ c: String) { data.profile.city = c; persist() }

    // MARK: Quotes
    func saveQuote(_ q: Quote) {
        if let i = data.quotes.firstIndex(where: { $0.id == q.id }) { data.quotes[i] = q } else { data.quotes.append(q) }
        persist()
    }
    func deleteQuote(_ q: Quote) { data.quotes.removeAll { $0.id == q.id }; persist() }
    func toggleBooked(_ q: Quote) {
        if let i = data.quotes.firstIndex(where: { $0.id == q.id }) { data.quotes[i].booked.toggle(); persist() }
    }

    // MARK: Budget
    func applyTemplate(_ t: BudgetTemplate, totalRupees: Int64?) {
        data.expenses = []
        let base = max(1, t.lines.reduce(Int64(0)) { $0 + $1.planned })
        var lines: [BudgetLine] = []
        for (i, l) in t.lines.enumerated() {
            var v = l.planned
            if let total = totalRupees, total > 0 {
                v = Int64((Double(total) * Double(l.planned) / Double(base) / 500.0).rounded()) * 500
            }
            lines.append(BudgetLine(key: l.key, nameNe: l.nameNe, nameEn: l.nameEn, category: l.category ?? "other", plannedPaisa: v * 100, sortOrder: i))
        }
        data.budgetLines = lines
        data.totalBudgetPaisa = lines.reduce(0) { $0 + $1.plannedPaisa }
        data.profile.templateId = t.id
        data.profile.guests = t.guests
        persist()
    }

    func addLine(name: String, plannedPaisa: Int64) {
        let order = (data.budgetLines.map { $0.sortOrder }.max() ?? 0) + 1
        let ne = language == .nepali
        data.budgetLines.append(BudgetLine(nameNe: ne ? name : "", nameEn: name, plannedPaisa: plannedPaisa, sortOrder: order))
        persist()
    }

    func deleteLine(_ l: BudgetLine) {
        data.expenses.removeAll { $0.lineId == l.id }
        data.budgetLines.removeAll { $0.id == l.id }
        persist()
    }

    func addExpense(lineId: UUID, title: String, amountPaisa: Int64) {
        data.expenses.append(Expense(lineId: lineId, title: title, amountPaisa: amountPaisa, epochDay: Fmt.todayEpochDay()))
        persist()
    }
    func deleteExpense(_ e: Expense) { data.expenses.removeAll { $0.id == e.id }; persist() }

    // MARK: Tasks
    func ensureBuiltInTasks() {
        let existing = Set(data.tasks.map { $0.id })
        var changed = false
        for (i, t) in rituals.tasks.enumerated() where !existing.contains(t.id) {
            data.tasks.append(ChecklistTask(id: t.id, stage: t.stage, sortOrder: i))
            changed = true
        }
        if changed { persist() }
    }

    func setTaskDone(_ t: ChecklistTask, _ done: Bool) {
        if let i = data.tasks.firstIndex(where: { $0.id == t.id }) { data.tasks[i].done = done; persist() }
    }

    func addCustomTask(stage: String, title: String) {
        let ne = language == .nepali
        data.tasks.append(ChecklistTask(id: "c" + String(Int(Date().timeIntervalSince1970 * 1000)), stage: stage, custom: true,
                                        titleNe: ne ? title : "", titleEn: ne ? "" : title, sortOrder: 1000))
        persist()
    }
    func deleteTask(_ t: ChecklistTask) { data.tasks.removeAll { $0.id == t.id }; persist() }

    // MARK: Guests
    func saveGuest(_ g: Guest) {
        if let i = data.guests.firstIndex(where: { $0.id == g.id }) { data.guests[i] = g } else { data.guests.append(g) }
        persist()
    }
    func deleteGuest(_ g: Guest) { data.guests.removeAll { $0.id == g.id }; persist() }

    // MARK: Backup
    func persist() {
        guard !isUITesting else { return }
        var d = data
        d.exportedAtMillis = Int64(Date().timeIntervalSince1970 * 1000)
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted]
        if let out = try? enc.encode(d) { try? out.write(to: storageURL, options: .atomic) }
    }

    @discardableResult
    private func loadFromDisk() -> Bool {
        guard let raw = try? Data(contentsOf: storageURL), let d = try? JSONDecoder().decode(WeddingData.self, from: raw) else { return false }
        data = d
        return true
    }

    func backupFile() -> URL? {
        var d = data
        d.exportedAtMillis = Int64(Date().timeIntervalSince1970 * 1000)
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted]
        guard let out = try? enc.encode(d) else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("wedding_nepal_backup.json")
        try? out.write(to: url, options: .atomic)
        return url
    }

    func importBackup(_ raw: Data) -> Bool {
        guard let d = try? JSONDecoder().decode(WeddingData.self, from: raw), d.appId == "com.sidhakura.weddingnepal" else { return false }
        data = d
        ensureBuiltInTasks()
        persist()
        return true
    }

    func clearAll() {
        let builtIn = data.tasks.filter { !$0.custom }.map { t -> ChecklistTask in var x = t; x.done = false; return x }
        data = WeddingData()
        data.tasks = builtIn
        UserDefaults.standard.set(true, forKey: "wn_sample_initialized")
        persist()
    }

    /// Realistic sample plan. Vendor names are generic placeholders; no phone numbers.
    func loadSample(persist shouldPersist: Bool = true) {
        var d = WeddingData()
        let today = Fmt.todayEpochDay()
        d.profile = WeddingProfile(brideName: "सुनिता", groomName: "राजेश", weddingEpochDay: today + 64, city: "kathmandu", guests: 300, templateId: "standard")
        var lineIds: [String: UUID] = [:]
        if let t = templates.first(where: { $0.id == "standard" }) {
            for (i, l) in t.lines.enumerated() {
                let bl = BudgetLine(key: l.key, nameNe: l.nameNe, nameEn: l.nameEn, category: l.category ?? "other", plannedPaisa: l.planned * 100, sortOrder: i)
                lineIds[l.key] = bl.id
                d.budgetLines.append(bl)
            }
            d.totalBudgetPaisa = t.lines.reduce(0) { $0 + $1.planned } * 100
        }
        func q(_ cat: String, _ name: String, _ quoted: Int64, _ adv: Int64, _ inc: String, _ booked: Bool) -> Quote {
            Quote(category: cat, vendorName: name, city: "kathmandu", quotedPaisa: quoted * 100, advancePaisa: adv * 100, includes: inc, booked: booked)
        }
        d.quotes = [
            q("venue", "प्यालेस A (नमुना)", 180000, 50000, "हल, स्टेज, साउन्ड, जेनेरेटर", true),
            q("venue", "प्यालेस B (नमुना)", 150000, 0, "हल भाडा मात्र", false),
            q("venue", "बैंक्वेट C (नमुना)", 210000, 0, "हल + बेसिक सजावट", false),
            q("photo", "स्टुडियो A (नमुना)", 95000, 25000, "२ दिन, २ फोटोग्राफर, एल्बम", true),
            q("photo", "स्टुडियो B (नमुना)", 120000, 0, "३ दिन, ड्रोन, सिनेम्याटिक", false),
            q("makeup", "मेकअप आर्टिस्ट A (नमुना)", 28000, 5000, "दुलही २ लुक + ट्रायल", true),
            q("makeup", "मेकअप आर्टिस्ट B (नमुना)", 22000, 0, "दुलही १ लुक", false),
            q("catering", "क्याटरर A (नमुना)", 1350, 0, "प्रति प्लेट, मांसाहारी", false),
            q("catering", "क्याटरर B (नमुना)", 1200, 0, "प्रति प्लेट, शाकाहारी", false),
            q("music", "पञ्चेबाजा समूह A (नमुना)", 32000, 10000, "९ जना, ४ घण्टा", true),
            q("decor", "डेकोर A (नमुना)", 85000, 20000, "मण्डप, स्टेज, गेट", true)
        ]
        func e(_ key: String, _ title: String, _ amt: Int64, _ daysAgo: Int) {
            if let id = lineIds[key] { d.expenses.append(Expense(lineId: id, title: title, amountPaisa: amt * 100, epochDay: today - daysAgo)) }
        }
        e("venue", "प्यालेस पेश्की", 50000, 40)
        e("photo", "फोटो स्टुडियो पेश्की", 25000, 35)
        e("makeup", "मेकअप ट्रायल + पेश्की", 5000, 20)
        e("music", "पञ्चेबाजा पेश्की", 10000, 18)
        e("decor", "सजावट पेश्की", 20000, 15)
        e("attire", "दुलहीको साडी र गहना", 185000, 12)
        e("car", "निमन्त्रणा कार्ड छापाइ", 18000, 8)
        e("priest", "पूजा सामग्री", 12000, 3)

        let doneIds = Set(rituals.tasks.filter { $0.daysBefore >= 30 }.map { $0.id })
        d.tasks = rituals.tasks.enumerated().map { i, t in ChecklistTask(id: t.id, stage: t.stage, done: doneIds.contains(t.id), sortOrder: i) }

        func g(_ name: String, _ side: String, _ n: Int, _ inv: Bool, _ r: String) -> Guest {
            Guest(name: name, side: side, headcount: n, invited: inv, rsvp: r)
        }
        d.guests = [
            g("मामा परिवार", GuestSide.bride, 5, true, Rsvp.yes),
            g("ठूलोबुबा परिवार", GuestSide.bride, 6, true, Rsvp.yes),
            g("सानीआमा परिवार", GuestSide.bride, 4, true, Rsvp.pending),
            g("छिमेकी दाइ", GuestSide.bride, 3, false, Rsvp.pending),
            g("फुपू परिवार", GuestSide.groom, 4, true, Rsvp.yes),
            g("काका परिवार", GuestSide.groom, 5, true, Rsvp.no),
            g("कार्यालय साथीहरू", GuestSide.groom, 8, true, Rsvp.pending),
            g("कलेज साथीहरू", GuestSide.groom, 6, false, Rsvp.pending)
        ]
        data = d
        UserDefaults.standard.set(true, forKey: "wn_sample_initialized")
        if shouldPersist { persist() }
    }

    // MARK: Summaries
    func textSummary() -> String {
        let l = language
        let ne = l == .nepali
        let b = budget
        let names = [profile.brideName, profile.groomName].filter { !$0.isEmpty }
        let couple = names.isEmpty ? (ne ? "हाम्रो बिहे" : "Our Wedding") : names.joined(separator: " ❤ ")
        var s = (ne ? "💍 बिहे बजेट सारांश — " : "💍 Wedding Budget Summary — ") + couple + "\n"
        if profile.weddingEpochDay >= 0 { s += (ne ? "बिहेको मिति: " : "Wedding date: ") + Fmt.formatDay(profile.weddingEpochDay) + "\n" }
        s += "\n" + (ne ? "कुल बजेट: " : "Total budget: ") + Fmt.currency(b.totalBudgetPaisa, l)
        s += "\n" + (ne ? "खर्च भयो: " : "Spent: ") + Fmt.currency(b.spentPaisa, l)
        s += "\n" + (ne ? "बाँकी: " : "Remaining: ") + Fmt.currency(b.remainingPaisa, l) + "\n\n"
        for ls in b.lines {
            s += "• " + ls.line.name(l) + " | " + Fmt.currency(ls.line.plannedPaisa, l) + " | " + Fmt.currency(ls.spentPaisa, l) + (ls.over ? " ⚠" : "") + "\n"
        }
        let booked = data.quotes.filter { $0.booked }
        if !booked.isEmpty {
            s += "\n" + (ne ? "बुक भएका भेन्डर:" : "Booked vendors:") + "\n"
            for q in booked {
                s += "• " + q.vendorName + " — " + Fmt.currency(q.quotedPaisa, l) + (ne ? " (पेश्की " : " (advance ") + Fmt.currency(q.advancePaisa, l) + (ne ? ", बाँकी " : ", balance ") + Fmt.currency(q.balancePaisa, l) + ")\n"
            }
        }
        let rows = taskRows()
        let gs = guestStats
        s += "\n" + (ne ? "कार्य पूरा: " : "Tasks done: ") + "\(rows.filter { $0.task.done }.count)/\(rows.count)"
        s += "\n" + (ne ? "पाहुना: " : "Guests: ") + "\(gs.people)" + (ne ? " जना (" : " people (") + "\(gs.families)" + (ne ? " परिवार)" : " families)")
        s += "\n— Wedding Vendor Marketplace · Sidhakura"
        return s
    }

    func pdfSummaryFile() -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("wedding_budget_summary.pdf")
        let page = CGRect(x: 0, y: 0, width: 595, height: 842)
        let renderer = UIGraphicsPDFRenderer(bounds: page)
        let l = language
        let ne = l == .nepali
        let b = budget
        do {
            try renderer.writePDF(to: url) { ctx in
                var y: CGFloat = 0
                func header() {
                    UIColor(red: 0.624, green: 0.071, blue: 0.224, alpha: 1).setFill()
                    ctx.cgContext.fill(CGRect(x: 0, y: 0, width: 595, height: 96))
                    UIColor(red: 0.851, green: 0.467, blue: 0.024, alpha: 1).setFill()
                    ctx.cgContext.fill(CGRect(x: 0, y: 96, width: 595, height: 6))
                    let title = ne ? "बिहे बजेट सारांश / Wedding Budget Summary" : "Wedding Budget Summary / बिहे बजेट सारांश"
                    (title as NSString).draw(at: CGPoint(x: 36, y: 26), withAttributes: [.font: UIFont.boldSystemFont(ofSize: 20), .foregroundColor: UIColor.white])
                    let names = [profile.brideName, profile.groomName].filter { !$0.isEmpty }.joined(separator: " & ")
                    let sub = names + (profile.weddingEpochDay >= 0 ? "  •  " + Fmt.formatDay(profile.weddingEpochDay) : "")
                    (sub as NSString).draw(at: CGPoint(x: 36, y: 58), withAttributes: [.font: UIFont.systemFont(ofSize: 12), .foregroundColor: UIColor(red: 0.99, green: 0.9, blue: 0.54, alpha: 1)])
                    ("Wedding Vendor Marketplace · Sidhakura" as NSString).draw(at: CGPoint(x: 36, y: 76), withAttributes: [.font: UIFont.systemFont(ofSize: 11), .foregroundColor: UIColor(red: 0.99, green: 0.9, blue: 0.54, alpha: 1)])
                    y = 124
                }
                ctx.beginPage()
                header()
                let body: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 11), .foregroundColor: UIColor.black]
                let bold: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 11), .foregroundColor: UIColor.black]
                let totals = [
                    (ne ? "कुल बजेट" : "Total budget", Fmt.currency(b.totalBudgetPaisa, l)),
                    (ne ? "खर्च" : "Spent", Fmt.currency(b.spentPaisa, l)),
                    (ne ? "बाँकी" : "Remaining", Fmt.currency(b.remainingPaisa, l))
                ]
                for (i, t) in totals.enumerated() {
                    let x = CGFloat(36 + i * 180)
                    (t.0 as NSString).draw(at: CGPoint(x: x, y: y), withAttributes: body)
                    (t.1 as NSString).draw(at: CGPoint(x: x, y: y + 16), withAttributes: [.font: UIFont.boldSystemFont(ofSize: 15), .foregroundColor: UIColor(red: 0.624, green: 0.071, blue: 0.224, alpha: 1)])
                }
                y += 52
                ((ne ? "शीर्षक" : "Budget line") as NSString).draw(at: CGPoint(x: 36, y: y), withAttributes: bold)
                ((ne ? "योजना" : "Planned") as NSString).draw(at: CGPoint(x: 300, y: y), withAttributes: bold)
                ((ne ? "खर्च" : "Spent") as NSString).draw(at: CGPoint(x: 410, y: y), withAttributes: bold)
                ((ne ? "बाँकी" : "Remaining") as NSString).draw(at: CGPoint(x: 500, y: y), withAttributes: bold)
                y += 22
                for ls in b.lines {
                    if y > 780 { ctx.beginPage(); header() }
                    (ls.line.name(l) as NSString).draw(at: CGPoint(x: 36, y: y), withAttributes: body)
                    (Fmt.currency(ls.line.plannedPaisa, l) as NSString).draw(at: CGPoint(x: 300, y: y), withAttributes: body)
                    (Fmt.currency(ls.spentPaisa, l) as NSString).draw(at: CGPoint(x: 410, y: y), withAttributes: body)
                    (Fmt.currency(ls.remainingPaisa, l) as NSString).draw(at: CGPoint(x: 500, y: y), withAttributes: body)
                    y += 20
                }
                let booked = data.quotes.filter { $0.booked }
                if !booked.isEmpty {
                    y += 14
                    if y > 760 { ctx.beginPage(); header() }
                    ((ne ? "बुक भएका भेन्डर / Booked vendors" : "Booked vendors") as NSString).draw(at: CGPoint(x: 36, y: y), withAttributes: bold)
                    y += 20
                    for q in booked {
                        if y > 780 { ctx.beginPage(); header() }
                        (q.vendorName as NSString).draw(at: CGPoint(x: 36, y: y), withAttributes: body)
                        (Fmt.currency(q.quotedPaisa, l) as NSString).draw(at: CGPoint(x: 300, y: y), withAttributes: body)
                        (((ne ? "पेश्की " : "Adv ") + Fmt.currency(q.advancePaisa, l)) as NSString).draw(at: CGPoint(x: 410, y: y), withAttributes: body)
                        (((ne ? "बाँकी " : "Bal ") + Fmt.currency(q.balancePaisa, l)) as NSString).draw(at: CGPoint(x: 500, y: y), withAttributes: body)
                        y += 20
                    }
                }
            }
            return url
        } catch {
            return nil
        }
    }
}
