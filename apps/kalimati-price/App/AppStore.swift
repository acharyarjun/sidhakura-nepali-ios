import Foundation
import SwiftUI

enum RefreshStatus {
    case idle, loading, live, cached, offline
}

@MainActor
final class AppStore: ObservableObject {
    static let dailyEn = URL(string: "https://kalimatimarket.gov.np/api/daily-prices/en")!
    static let dailyNp = URL(string: "https://kalimatimarket.gov.np/api/daily-prices/np")!

    let baseline: PriceDataset
    let isUITesting: Bool

    @Published var language: AppLanguage { didSet { save() } }
    @Published var items: [Commodity]
    @Published var priceDate: String
    @Published var status: RefreshStatus = .idle
    @Published var favorites: Set<String> { didSet { save() } }
    @Published var margin: Int { didSet { save() } }
    @Published var priceMode: PriceMode { didSet { save() } }
    @Published var basket: [BasketLine] { didSet { save() } }
    @Published var savedLists: [SavedList] { didSet { save() } }
    @Published var alerts: [PriceAlert] { didSet { save() } }

    private let defaults = UserDefaults.standard

    init() {
        let base = PriceLogic.loadBaseline()
        baseline = base
        items = base.items
        priceDate = base.priceDate
        isUITesting = ProcessInfo.processInfo.arguments.contains("-UITesting")
        if isUITesting {
            language = .en
            favorites = ["tomato-big-indian", "potato-red-long", "onion-dry-indian", "brd-leaf-mustard", "apple-fuji"]
            margin = 20
            priceMode = .wholesale
            let demoBasket = [BasketLine(itemId: "tomato-big-indian", qty: 1), BasketLine(itemId: "potato-red-long", qty: 2),
                              BasketLine(itemId: "onion-dry-indian", qty: 1), BasketLine(itemId: "brd-leaf-mustard", qty: 0.5),
                              BasketLine(itemId: "banana-malbhog", qty: 1)]
            basket = demoBasket
            savedLists = [SavedList(name: "Weekly vegetables", lines: demoBasket)]
            alerts = [PriceAlert(itemId: "tomato-big-indian", below: 70, above: nil)]
        } else {
            language = AppLanguage(rawValue: defaults.string(forKey: "kp_language") ?? "NE") ?? .ne
            if let fav = defaults.stringArray(forKey: "kp_favorites") {
                favorites = Set(fav)
            } else {
                favorites = ["tomato-big-indian", "potato-red-long", "onion-dry-indian", "brd-leaf-mustard"]
            }
            let m = defaults.integer(forKey: "kp_margin")
            margin = m == 0 ? 20 : m
            priceMode = PriceMode(rawValue: defaults.string(forKey: "kp_mode") ?? "WHOLESALE") ?? .wholesale
            basket = Self.decode([BasketLine].self, defaults.data(forKey: "kp_basket")) ?? []
            savedLists = Self.decode([SavedList].self, defaults.data(forKey: "kp_lists")) ?? []
            alerts = Self.decode([PriceAlert].self, defaults.data(forKey: "kp_alerts")) ?? []
            applyCachedLive()
        }
    }

    private static func decode<T: Decodable>(_ type: T.Type, _ data: Data?) -> T? {
        guard let d = data else { return nil }
        return try? JSONDecoder().decode(type, from: d)
    }

    private func save() {
        guard !isUITesting else { return }
        defaults.set(language.rawValue, forKey: "kp_language")
        defaults.set(Array(favorites), forKey: "kp_favorites")
        defaults.set(margin, forKey: "kp_margin")
        defaults.set(priceMode.rawValue, forKey: "kp_mode")
        defaults.set(try? JSONEncoder().encode(basket), forKey: "kp_basket")
        defaults.set(try? JSONEncoder().encode(savedLists), forKey: "kp_lists")
        defaults.set(try? JSONEncoder().encode(alerts), forKey: "kp_alerts")
    }

    var itemMap: [String: Commodity] {
        Dictionary(items.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
    }

    func byId(_ id: String) -> Commodity? { items.first { $0.id == id } }

    func toggleLanguage() { language = language == .ne ? .en : .ne }

    func toggleFavorite(_ id: String) {
        if favorites.contains(id) { favorites.remove(id) } else { favorites.insert(id) }
    }

    func updateMargin(_ m: Int) { margin = min(60, max(0, m)) }

    // MARK: Basket

    func addToBasket(_ id: String, _ qty: Double) {
        if let i = basket.firstIndex(where: { $0.itemId == id }) {
            basket[i].qty += qty
        } else {
            basket.append(BasketLine(itemId: id, qty: qty))
        }
    }

    func setBasketQty(_ id: String, _ qty: Double) {
        if qty <= 0.0001 {
            basket.removeAll { $0.itemId == id }
        } else if let i = basket.firstIndex(where: { $0.itemId == id }) {
            basket[i].qty = qty
        }
    }

    func clearBasket() { basket = [] }

    func saveCurrentList(_ name: String) {
        let n = name.trimmingCharacters(in: .whitespaces)
        guard !basket.isEmpty, !n.isEmpty else { return }
        savedLists.removeAll { $0.name == n }
        savedLists.append(SavedList(name: n, lines: basket))
    }

    func loadSavedList(_ list: SavedList) { basket = list.lines }
    func deleteSavedList(_ name: String) { savedLists.removeAll { $0.name == name } }

    // MARK: Alerts

    func setAlert(_ alert: PriceAlert) {
        alerts.removeAll { $0.itemId == alert.itemId }
        if alert.below != nil || alert.above != nil { alerts.append(alert) }
    }
    func removeAlert(_ id: String) { alerts.removeAll { $0.itemId == id } }
    func alertFor(_ id: String) -> PriceAlert? { alerts.first { $0.itemId == id } }

    // MARK: Live refresh

    private var cacheURL: URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?.appendingPathComponent("kalimati_live_cache.json")
    }

    private func applyCachedLive() {
        guard let url = cacheURL, let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return }
        let en = (obj["en"] as? String)?.data(using: .utf8)
        let np = (obj["np"] as? String)?.data(using: .utf8)
        let (date, live) = PriceLogic.parseLive(en: en, np: np)
        let (merged, matched) = PriceLogic.mergeLive(baseline.items, live)
        if matched > 0 {
            items = merged
            if let d = date { priceDate = d }
            status = .cached
        }
    }

    private func fetch(_ url: URL) async -> Data? {
        var req = URLRequest(url: url)
        req.timeoutInterval = 12
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse, (200...299).contains(http.statusCode) else { return nil }
            return data
        } catch {
            return nil
        }
    }

    func refresh() async {
        if isUITesting { return }
        status = .loading
        async let enTask = fetch(Self.dailyEn)
        async let npTask = fetch(Self.dailyNp)
        let en = await enTask
        let np = await npTask
        if en == nil && np == nil {
            status = status == .cached || items.contains(where: { $0.liveUpdated == true }) ? .cached : .offline
            return
        }
        let (date, live) = PriceLogic.parseLive(en: en, np: np)
        let (merged, matched) = PriceLogic.mergeLive(baseline.items, live)
        guard matched > 0 else {
            status = .offline
            return
        }
        items = merged
        if let d = date { priceDate = d }
        status = .live
        if let url = cacheURL {
            var obj: [String: Any] = [:]
            if let e = en { obj["en"] = String(data: e, encoding: .utf8) }
            if let n = np { obj["np"] = String(data: n, encoding: .utf8) }
            if let data = try? JSONSerialization.data(withJSONObject: obj) { try? data.write(to: url) }
        }
    }

    /// 30-day history from the Board's public price-trend endpoint; nil when offline.
    func loadLongHistory(_ c: Commodity) async -> [(String, Double)]? {
        guard let apiId = c.apiId, !isUITesting,
              let url = URL(string: "https://kalimatimarket.gov.np/api/price-history/\(apiId)") else { return nil }
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.dateFormat = "yyyy-MM-dd"
        let to = fmt.string(from: Date())
        let from = fmt.string(from: Date().addingTimeInterval(-30 * 24 * 3600))
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.timeoutInterval = 12
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.setValue("XMLHttpRequest", forHTTPHeaderField: "X-Requested-With")
        req.httpBody = "locale=en&from=\(from)&to=\(to)".data(using: .utf8)
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse, (200...299).contains(http.statusCode),
                  let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let prices = obj["prices"] as? [String: Any],
                  let dates = prices["date"] as? [Any],
                  let avg = prices["avg"] as? [Any] else { return nil }
            var out: [(String, Double)] = []
            for i in 0..<min(dates.count, avg.count) {
                if avg[i] is NSNull { continue }
                out.append(("\(dates[i])", PriceLogic.parseNumber(avg[i])))
            }
            return out.count >= 2 ? out : nil
        } catch {
            return nil
        }
    }
}
