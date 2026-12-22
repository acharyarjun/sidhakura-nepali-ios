import Foundation
import SwiftUI

enum FeedStatus { case snapshot, cached, live, offline }

@MainActor
final class AppStore: ObservableObject {
    @Published var lang: AppLanguage = .ne
    @Published var fontSize: FontSize = .medium
    @Published var theme: ThemeMode = .system
    @Published var stories: [Story] = []
    @Published var status: FeedStatus = .snapshot
    @Published var refreshing = false
    @Published var lastRefresh: Date? = nil
    @Published var homeDistricts: [String] = []
    @Published var savedIds: [Int] = []
    @Published var readIds: Set<Int> = []
    @Published var loaded = false

    let directory: Directory
    let tagger: Tagger
    private var savedStories: [Story] = []
    private let defaults = UserDefaults.standard
    static let maxHome = 5
    static let maxStored = 400

    var ne: Bool { lang == .ne }
    func t(_ nepali: String, _ english: String) -> String { ne ? nepali : english }

    private static func bundleJSON(_ name: String) -> Data {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"), let data = try? Data(contentsOf: url) else { return Data() }
        return data
    }

    private static func fileURL(_ name: String) -> URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent(name)
    }

    init() {
        let dirFile = (try? JSONDecoder().decode(DirectoryFile.self, from: Self.bundleJSON("districts"))) ?? DirectoryFile(provinces: [], districts: [])
        directory = Directory(dirFile)
        tagger = Tagger(directory)
        if let l = defaults.string(forKey: "lang"), let v = AppLanguage(rawValue: l) { lang = v }
        if let f = defaults.string(forKey: "font"), let v = FontSize(rawValue: f) { fontSize = v }
        if let m = defaults.string(forKey: "theme"), let v = ThemeMode(rawValue: m) { theme = v }
        homeDistricts = defaults.stringArray(forKey: "home") ?? []
        savedIds = (defaults.array(forKey: "saved") as? [Int]) ?? []
        readIds = Set((defaults.array(forKey: "read") as? [Int]) ?? [])
        if defaults.object(forKey: "lastRefresh") != nil { lastRefresh = Date(timeIntervalSince1970: defaults.double(forKey: "lastRefresh")) }
    }

    var isUITesting: Bool { ProcessInfo.processInfo.arguments.contains("--uitesting") }

    // MARK: offline
    func loadOffline() async {
        let snapshot = (try? JSONDecoder().decode(SnapshotFile.self, from: Self.bundleJSON("digest_snapshot")))?.stories ?? []
        var cached: [Story] = []
        if let data = try? Data(contentsOf: Self.fileURL("digest_cache.json")) {
            cached = (try? JSONDecoder().decode([Story].self, from: data)) ?? []
        }
        if let data = try? Data(contentsOf: Self.fileURL("saved_stories.json")) {
            savedStories = (try? JSONDecoder().decode([Story].self, from: data)) ?? []
        }
        if isUITesting {
            stories = snapshot
            homeDistricts = ["kathmandu", "kaski", "morang"]
            status = .snapshot
        } else if !cached.isEmpty {
            stories = Self.merge(cached, snapshot)
            status = .cached
        } else {
            stories = snapshot
            status = .snapshot
        }
        loaded = true
    }

    static func merge(_ primary: [Story], _ secondary: [Story]) -> [Story] {
        var map: [Int: Story] = [:]
        for s in primary { map[s.id] = s }
        for s in secondary where map[s.id] == nil { map[s.id] = s }
        return map.values.sorted { $0.id > $1.id }
    }

    private func persistCache() {
        if let data = try? JSONEncoder().encode(stories) { try? data.write(to: Self.fileURL("digest_cache.json"), options: .atomic) }
    }

    private func persistSaved() {
        if let data = try? JSONEncoder().encode(savedStories) { try? data.write(to: Self.fileURL("saved_stories.json"), options: .atomic) }
    }

    // MARK: network
    nonisolated static func fetch(_ urlString: String) async -> String? {
        guard let url = URL(string: urlString) else { return nil }
        var req = URLRequest(url: url, timeoutInterval: 15)
        req.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) DistrictNewsDigest/1.0 Sidhakura", forHTTPHeaderField: "User-Agent")
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            if let http = resp as? HTTPURLResponse, !(200...299).contains(http.statusCode) { return nil }
            return String(data: data, encoding: .utf8)
        } catch {
            return nil
        }
    }

    func refresh() async {
        if refreshing || isUITesting { return }
        refreshing = true
        defer { refreshing = false }
        let current = stories
        let tagger = self.tagger

        enum Kind { case rss, latest, province(String) }
        var jobs: [(Kind, String)] = [(.rss, NewsParser.rss)]
        jobs += NewsParser.latestPages.map { (.latest, $0) }
        jobs += NewsParser.provincePages.map { (.province($0.0), $0.1) }

        let pages: [(Kind, String?)] = await withTaskGroup(of: (Int, String?).self) { group in
            for (i, job) in jobs.enumerated() {
                group.addTask { (i, await Self.fetch(job.1)) }
            }
            var results = [(Kind, String?)](repeating: (.latest, nil), count: jobs.count)
            for await (i, body) in group { results[i] = (jobs[i].0, body) }
            return results
        }

        var order: [Int] = []
        var entries: [Int: ListingEntry] = [:]
        var published: [Int: String] = [:]
        var anyOk = false
        func add(_ e: ListingEntry) {
            if var prev = entries[e.id] {
                if prev.title.isEmpty { prev.title = e.title }
                if prev.image.isEmpty { prev.image = e.image }
                prev.provinces.formUnion(e.provinces)
                entries[e.id] = prev
            } else {
                entries[e.id] = e
                order.append(e.id)
            }
        }
        for (kind, body) in pages {
            guard let body = body else { continue }
            anyOk = true
            switch kind {
            case .rss:
                for (e, pub) in NewsParser.parseRss(body) { add(e); if !pub.isEmpty { published[e.id] = pub } }
            case .latest:
                NewsParser.parseLatestListing(body).forEach { add($0) }
            case .province(let p):
                NewsParser.parseProvinceListing(body, province: p).forEach { add($0) }
            }
        }
        guard anyOk else { status = .offline; return }

        let known = Dictionary(current.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        let needDetail = order.compactMap { entries[$0] }.filter { e in
            guard let k = known[e.id] else { return true }
            return !k.hasBody && !k.video
        }.sorted { $0.id > $1.id }.prefix(45)

        let details: [Int: DetailParsed] = await withTaskGroup(of: (Int, DetailParsed?).self) { group in
            var iterator = Array(needDetail)
            var running = 0
            var out: [Int: DetailParsed] = [:]
            func schedule(_ e: ListingEntry) {
                group.addTask {
                    guard let html = await Self.fetch(NewsParser.detailUrl(e.id)) else { return (e.id, nil) }
                    return (e.id, NewsParser.parseDetail(html, id: e.id))
                }
            }
            while running < 6 && !iterator.isEmpty { schedule(iterator.removeFirst()); running += 1 }
            for await (id, d) in group {
                if let d = d { out[id] = d }
                if !iterator.isEmpty { schedule(iterator.removeFirst()) }
            }
            return out
        }

        var fresh: [Story] = []
        for id in order {
            guard let e = entries[id] else { continue }
            let old = known[id]
            let d = details[id]
            if let old = old, d == nil { fresh.append(old); continue }
            var title = d?.title ?? ""
            if title.isEmpty { title = e.title.isEmpty ? (old?.title ?? "") : e.title }
            if title.isEmpty { continue }
            let paras = d?.paragraphs ?? old?.body ?? []
            let category = d?.category ?? old?.category ?? ""
            let tags = tagger.tag(title: title, paragraphs: paras, provinceSources: e.provinces)
            var image = d?.image ?? ""
            if image.isEmpty { image = e.image.isEmpty ? (old?.image ?? "") : e.image }
            var dateBs = d?.dateBs ?? ""
            if dateBs.isEmpty { dateBs = old?.dateBs ?? "" }
            fresh.append(Story(id: id, title: title, summary: String((paras.first ?? "").prefix(220)), body: paras,
                               url: NewsParser.detailUrl(id), image: image, category: category, dateBs: dateBs,
                               published: published[id] ?? old?.published ?? "", dateline: tags.dateline,
                               districts: tags.districts, provinces: tags.provinces, national: tags.national,
                               video: category == "भिडियो ग्यालरी" || paras.isEmpty))
        }
        stories = Array(Self.merge(fresh, current).prefix(Self.maxStored))
        status = .live
        lastRefresh = Date()
        defaults.set(lastRefresh!.timeIntervalSince1970, forKey: "lastRefresh")
        persistCache()
    }

    func ensureBody(_ id: Int) async {
        guard let s = story(id), !s.hasBody, !s.video else { return }
        guard let html = await Self.fetch(NewsParser.detailUrl(id)), let d = NewsParser.parseDetail(html, id: id) else { return }
        let tags = tagger.tag(title: d.title, paragraphs: d.paragraphs, provinceSources: [])
        func updated(_ o: Story) -> Story {
            var n = o
            if !d.title.isEmpty { n.title = d.title }
            n.body = d.paragraphs
            if let f = d.paragraphs.first { n.summary = String(f.prefix(220)) }
            if !d.image.isEmpty { n.image = d.image }
            if !d.category.isEmpty { n.category = d.category }
            if !d.dateBs.isEmpty { n.dateBs = d.dateBs }
            if o.districts.isEmpty && o.provinces.isEmpty {
                n.districts = tags.districts; n.provinces = tags.provinces; n.scope = tags.national ? "national" : "local"
            }
            n.dateline = tags.dateline
            return n
        }
        stories = stories.map { $0.id == id ? updated($0) : $0 }
        savedStories = savedStories.map { $0.id == id ? updated($0) : $0 }
        persistSaved()
        persistCache()
    }

    func story(_ id: Int) -> Story? { stories.first { $0.id == id } ?? savedStories.first { $0.id == id } }

    // MARK: preferences
    func setLanguage(_ l: AppLanguage) { lang = l; defaults.set(l.rawValue, forKey: "lang") }
    func toggleLang() { setLanguage(ne ? .en : .ne) }
    func setFont(_ f: FontSize) { fontSize = f; defaults.set(f.rawValue, forKey: "font") }
    func stepFont(_ delta: Int) {
        let all = FontSize.allCases
        let i = min(max(all.firstIndex(of: fontSize)! + delta, 0), all.count - 1)
        setFont(all[i])
    }
    func setTheme(_ m: ThemeMode) { theme = m; defaults.set(m.rawValue, forKey: "theme") }

    func isHome(_ id: String) -> Bool { homeDistricts.contains(id) }
    @discardableResult
    func toggleHome(_ id: String) -> Bool {
        if let i = homeDistricts.firstIndex(of: id) { homeDistricts.remove(at: i) }
        else {
            if homeDistricts.count >= Self.maxHome { return false }
            homeDistricts.append(id)
        }
        defaults.set(homeDistricts, forKey: "home")
        return true
    }

    func isSaved(_ id: Int) -> Bool { savedIds.contains(id) }
    func toggleSaved(_ s: Story) {
        if let i = savedIds.firstIndex(of: s.id) {
            savedIds.remove(at: i)
            savedStories.removeAll { $0.id == s.id }
        } else {
            savedIds.insert(s.id, at: 0)
            savedStories.removeAll { $0.id == s.id }
            savedStories.insert(s, at: 0)
        }
        defaults.set(savedIds, forKey: "saved")
        persistSaved()
    }
    func savedList() -> [Story] { savedIds.compactMap { story($0) } }

    func markRead(_ id: Int) {
        guard !readIds.contains(id) else { return }
        readIds.insert(id)
        defaults.set(Array(readIds.suffix(600)), forKey: "read")
    }

    // MARK: queries
    func district(_ id: String) -> District? { directory.districtById[id] }
    func province(_ id: String) -> Province? { directory.provinceById[id] }
    func forDistrict(_ id: String) -> [Story] { stories.filter { $0.districts.contains(id) } }
    func forProvince(_ id: String) -> [Story] { stories.filter { $0.provinces.contains(id) } }

    func morningDigest() -> [Story] {
        if homeDistricts.isEmpty { return stories }
        let provs = Set(homeDistricts.compactMap { district($0)?.province })
        let home = stories.filter { s in s.districts.contains { homeDistricts.contains($0) } }
        let homeIds = Set(home.map { $0.id })
        let prov = stories.filter { s in !homeIds.contains(s.id) && s.provinces.contains { provs.contains($0) } }
        let provIds = Set(prov.map { $0.id })
        let national = stories.filter { $0.national && !homeIds.contains($0.id) && !provIds.contains($0.id) }.prefix(12)
        return home + prov + national
    }

    func search(_ query: String) -> [Story] {
        let q = TextNorm.normalize(query.trimmingCharacters(in: .whitespacesAndNewlines))
        if q.isEmpty { return [] }
        let districtIds = Set(directory.districts.filter { $0.matches(q) }.map { $0.id })
        return stories.filter { s in
            s.title.localizedCaseInsensitiveContains(q) || s.summary.localizedCaseInsensitiveContains(q) ||
                s.districts.contains { districtIds.contains($0) }
        }
    }

    func statusText() -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        let time = lastRefresh.map { TextNorm.num(f.string(from: $0), lang) } ?? ""
        switch status {
        case .live: return t("प्रत्यक्ष · अद्यावधिक ", "Live · updated ") + time
        case .cached: return t("अफलाइन · सुरक्षित गरिएको डाइजेस्ट", "Offline · saved digest")
        case .offline: return t("इन्टरनेट छैन · अफलाइन डाइजेस्ट देखाइँदै", "No internet · showing offline digest")
        case .snapshot: return t("अफलाइन · सिधाकुरा डाइजेस्ट", "Offline · Sidhakura digest")
        }
    }
}
