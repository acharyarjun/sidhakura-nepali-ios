import Foundation
import SwiftUI

final class AppStore: ObservableObject {
    @Published var lang: AppLanguage {
        didSet { UserDefaults.standard.set(lang.rawValue, forKey: "lang") }
    }
    @Published var cityId: String {
        didSet { UserDefaults.standard.set(cityId, forKey: "city") }
    }
    @Published var technicians: [Technician] = [] {
        didSet { saveTechnicians() }
    }
    /// Estimate cart: rate id -> quantity (kept in insertion order via cartOrder).
    @Published var cart: [String: Int] = [:]
    @Published var cartOrder: [String] = []

    let cities: [City]
    let categories: [Category]
    let rates: [RateCard]
    let helplines: HelplineFile

    init() {
        let saved = UserDefaults.standard.string(forKey: "lang") ?? "NE"
        lang = saved == "EN" ? .en : .ne
        cityId = UserDefaults.standard.string(forKey: "city") ?? "ktm"
        let schema = ContentLoader.load("schema", as: SchemaFile.self)
        cities = schema?.cities ?? [City(id: "ktm", ne: "काठमाडौं उपत्यका", en: "Kathmandu Valley", factor: 1)]
        categories = schema?.categories ?? []
        rates = ContentLoader.load("rates", as: [RateCard].self) ?? []
        helplines = ContentLoader.load("helplines", as: HelplineFile.self) ?? HelplineFile(verifiedOn: "", items: [], safetyTipsNe: [], safetyTipsEn: [])
        technicians = Self.loadTechnicians()
        if ProcessInfo.processInfo.arguments.contains("--sample-data") && technicians.isEmpty {
            technicians = Self.sampleTechnicians
        }
    }

    func t(_ ne: String, _ en: String) -> String { lang == .ne ? ne : en }
    func toggleLang() { lang = lang == .ne ? .en : .ne }

    var city: City { cities.first { $0.id == cityId } ?? cities[0] }
    func city(_ id: String) -> City { cities.first { $0.id == id } ?? cities[0] }
    func category(_ id: String) -> Category? { categories.first { $0.id == id } }
    func rate(_ id: String) -> RateCard? { rates.first { $0.id == id } }

    func search(_ query: String, category: String?) -> [RateCard] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        return rates.filter { r in
            if let c = category, r.category != c { return false }
            if q.isEmpty { return true }
            if r.searchText.contains(q) { return true }
            if let cat = self.category(r.category), cat.ne.contains(q) || cat.en.lowercased().contains(q) { return true }
            return false
        }
    }

    // MARK: cart
    func addToCart(_ id: String) {
        if cart[id] == nil { cartOrder.append(id) }
        cart[id] = (cart[id] ?? 0) + 1
    }
    func setQty(_ id: String, _ q: Int) {
        if q <= 0 { removeFromCart(id) } else { cart[id] = min(q, 9999) }
    }
    func removeFromCart(_ id: String) {
        cart[id] = nil
        cartOrder.removeAll { $0 == id }
    }
    var cartLines: [(RateCard, Int)] {
        cartOrder.compactMap { id in rate(id).map { ($0, cart[id] ?? 1) } }
    }

    // MARK: technicians persistence (app-private Documents)
    private static var bookURL: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("technicians.json")
    }

    private static func loadTechnicians() -> [Technician] {
        guard let data = try? Data(contentsOf: bookURL) else { return [] }
        return decodeBackup(data) ?? []
    }

    private func saveTechnicians() {
        if ProcessInfo.processInfo.arguments.contains("--sample-data") { return }
        let backup = TechnicianBackup(app: "com.sidhakura.localservices", type: "trusted_technicians_backup", version: 1,
                                      exportedAt: Date().timeIntervalSince1970 * 1000, technicians: technicians)
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted]
        if let data = try? enc.encode(backup) { try? data.write(to: Self.bookURL, options: .atomic) }
    }

    static func decodeBackup(_ data: Data) -> [Technician]? {
        if let b = try? JSONDecoder().decode(TechnicianBackup.self, from: data) { return b.technicians }
        if let arr = try? JSONDecoder().decode([Technician].self, from: data) { return arr }
        // Tolerate Android backups / missing optional fields via loose JSON parsing.
        guard let obj = try? JSONSerialization.jsonObject(with: data) else { return nil }
        let list: [[String: Any]]
        if let a = obj as? [[String: Any]] { list = a }
        else if let d = obj as? [String: Any], let a = d["technicians"] as? [[String: Any]] { list = a }
        else { return nil }
        return list.enumerated().compactMap { i, o in
            guard let name = o["name"] as? String else { return nil }
            let jobs = (o["jobs"] as? [[String: Any]] ?? []).enumerated().map { k, j in
                JobLog(id: j["id"] as? String ?? "j\(k)",
                       dateMillis: (j["dateMillis"] as? Double) ?? Double(j["dateMillis"] as? Int ?? 0),
                       description: j["description"] as? String ?? "",
                       cost: j["cost"] as? Int ?? 0)
            }
            return Technician(id: (o["id"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "t\(i)_\(UUID().uuidString)",
                              name: name, phone: o["phone"] as? String ?? "", category: o["category"] as? String ?? "plumbing",
                              city: o["city"] as? String ?? "ktm", notes: o["notes"] as? String ?? "",
                              lastCost: o["lastCost"] as? Int ?? 0, rating: min(5, max(0, o["rating"] as? Int ?? 0)), jobs: jobs)
        }
    }

    func exportBackupURL() -> URL? {
        let backup = TechnicianBackup(app: "com.sidhakura.localservices", type: "trusted_technicians_backup", version: 1,
                                      exportedAt: Date().timeIntervalSince1970 * 1000, technicians: technicians)
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted]
        guard let data = try? enc.encode(backup) else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("local-services-technicians-backup.json")
        do { try data.write(to: url, options: .atomic); return url } catch { return nil }
    }

    /// Merges imported contacts; same id replaces the existing one. Returns count imported or nil if invalid.
    func importBackup(_ url: URL) -> Int? {
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url), let imported = Self.decodeBackup(data) else { return nil }
        var merged = technicians.filter { old in !imported.contains { $0.id == old.id } }
        merged.append(contentsOf: imported)
        technicians = merged
        return imported.count
    }

    static let sampleTechnicians: [Technician] = [
        Technician(id: "s1", name: "मेरो प्लम्बर", phone: "98XXXXXXXX", category: "plumbing", city: "ktm", notes: "समयमै आउने", lastCost: 500, rating: 5,
                   jobs: [JobLog(id: "sj1", dateMillis: 1797000000000, description: "धारा मर्मत", cost: 500)]),
        Technician(id: "s2", name: "घरको इलेक्ट्रिसियन", phone: "98XXXXXXXX", category: "electrical", city: "ktm", notes: "", lastCost: 900, rating: 4, jobs: []),
        Technician(id: "s3", name: "नजिकैको बाइक वर्कसप", phone: "98XXXXXXXX", category: "mechanic", city: "ktm", notes: "", lastCost: 1800, rating: 5, jobs: []),
        Technician(id: "s4", name: "एसी सर्भिस", phone: "98XXXXXXXX", category: "ac_fridge", city: "ktm", notes: "", lastCost: 1500, rating: 4, jobs: [])
    ]
}
