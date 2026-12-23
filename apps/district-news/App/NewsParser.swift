import Foundation

struct ListingEntry {
    let id: Int
    var title: String
    var image: String
    var provinces: Set<String>
}

struct DetailParsed {
    let id: Int
    let title: String
    let image: String
    let category: String
    let dateBs: String
    let paragraphs: [String]
}

struct Tags {
    let districts: [String]
    let provinces: [String]
    let national: Bool
    let dateline: String
}

enum NewsParser {
    static let base = "https://www.sidhakura.com"
    static let rss = base + "/feed/"
    static let latestPages = [1, 2, 3].map { base + "/search?q=&page=\($0)" }
    static let provincePages: [(String, String)] = [
        ("koshi", base + "/koshi_pradesh"), ("madhesh", base + "/madesh_pradesh"), ("bagmati", base + "/bagmati_pradesh"),
        ("gandaki", base + "/gandaki_pradesh"), ("lumbini", base + "/lumbini_pradesh"), ("karnali", base + "/karnali_pradesh"),
        ("sudurpashchim", base + "/sudurpashchim_pradesh")
    ]
    static func detailUrl(_ id: Int) -> String { base + "/detail/\(id)" }

    // MARK: regex helpers
    static func groups(_ pattern: String, in text: String, dotAll: Bool = false) -> [[String]] {
        var opts: NSRegularExpression.Options = []
        if dotAll { opts.insert(.dotMatchesLineSeparators) }
        guard let re = try? NSRegularExpression(pattern: pattern, options: opts) else { return [] }
        let ns = text as NSString
        return re.matches(in: text, range: NSRange(location: 0, length: ns.length)).map { m in
            (0..<m.numberOfRanges).map { i -> String in
                let r = m.range(at: i)
                return r.location == NSNotFound ? "" : ns.substring(with: r)
            }
        }
    }

    static func firstGroup(_ pattern: String, in text: String, _ group: Int = 1, dotAll: Bool = false) -> String? {
        groups(pattern, in: text, dotAll: dotAll).first.flatMap { $0.count > group ? $0[group] : nil }
    }

    static func decodeEntities(_ s: String) -> String {
        guard s.contains("&") else { return s }
        var t = s
        let named: [(String, String)] = [("&nbsp;", " "), ("&quot;", "\""), ("&#039;", "'"), ("&#39;", "'"), ("&apos;", "'"),
                                         ("&lt;", "<"), ("&gt;", ">"), ("&ndash;", "–"), ("&mdash;", "—"), ("&hellip;", "…"),
                                         ("&lsquo;", "‘"), ("&rsquo;", "’"), ("&ldquo;", "“"), ("&rdquo;", "”")]
        for (k, v) in named { t = t.replacingOccurrences(of: k, with: v) }
        for m in groups("&#(\\d+);", in: t).reversed() {
            if let code = UInt32(m[1]), let scalar = Unicode.Scalar(code) {
                t = t.replacingOccurrences(of: m[0], with: String(Character(scalar)))
            }
        }
        for m in groups("&#x([0-9a-fA-F]+);", in: t).reversed() {
            if let code = UInt32(m[1], radix: 16), let scalar = Unicode.Scalar(code) {
                t = t.replacingOccurrences(of: m[0], with: String(Character(scalar)))
            }
        }
        t = t.replacingOccurrences(of: "&amp;", with: "&")
        return t
    }

    static func replaceRegex(_ pattern: String, in text: String, with template: String, dotAll: Bool = false, caseInsensitive: Bool = false) -> String {
        var opts: NSRegularExpression.Options = []
        if dotAll { opts.insert(.dotMatchesLineSeparators) }
        if caseInsensitive { opts.insert(.caseInsensitive) }
        guard let re = try? NSRegularExpression(pattern: pattern, options: opts) else { return text }
        let ns = text as NSString
        return re.stringByReplacingMatches(in: text, range: NSRange(location: 0, length: ns.length), withTemplate: template)
    }

    static func collapseSpaces(_ s: String) -> String {
        replaceRegex("\\s+", in: s, with: " ").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: listings
    static func parseRss(_ xml: String) -> [(ListingEntry, String)] {
        var out: [(ListingEntry, String)] = []
        for m in groups("<item>(.*?)</item>", in: xml, dotAll: true) {
            let item = m[1]
            guard let idStr = firstGroup("detail/(\\d+)", in: item), let id = Int(idStr) else { continue }
            var title = firstGroup("<title>(.*?)</title>", in: item, dotAll: true) ?? ""
            title = title.replacingOccurrences(of: "<![CDATA[", with: "").replacingOccurrences(of: "]]>", with: "")
            title = decodeEntities(title.trimmingCharacters(in: .whitespacesAndNewlines))
            let img = firstGroup("<media:content[^>]*url=\"([^\"]+)\"", in: item) ?? ""
            let pub = (firstGroup("<pubDate>\\s*(.*?)\\s*</pubDate>", in: item, dotAll: true) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            out.append((ListingEntry(id: id, title: title, image: img, provinces: []), pub))
        }
        return out
    }

    static func parseLatestListing(_ html: String) -> [ListingEntry] {
        var order: [Int] = []
        var seen: [Int: ListingEntry] = [:]
        for m in groups("href=\"https://(?:www\\.)?sidhakura\\.com/detail/(\\d+)\"(?:\\s*title=\"([^\"]*)\")?", in: html) {
            guard let id = Int(m[1]) else { continue }
            let title = decodeEntities(m[2]).trimmingCharacters(in: .whitespacesAndNewlines)
            if var prev = seen[id] {
                if prev.title.isEmpty && !title.isEmpty { prev.title = title; seen[id] = prev }
            } else {
                seen[id] = ListingEntry(id: id, title: title, image: "", provinces: [])
                order.append(id)
            }
        }
        return order.compactMap { seen[$0] }
    }

    static func parseProvinceListing(_ html: String, province: String) -> [ListingEntry] {
        var seg = html
        if let r = html.range(of: "<h1 class=\"cat-name\"") { seg = String(html[r.lowerBound...]) }
        if let f = seg.range(of: "<footer") { seg = String(seg[..<f.lowerBound]) }
        return parseLatestListing(seg).map { e in
            var c = e
            c.provinces = [province]
            return c
        }
    }

    // MARK: detail
    static func meta(_ html: String, _ prop: String) -> String {
        let v = firstGroup("<meta[^>]*property=\"\(prop)\"[^>]*content=\"([^\"]*)\"", in: html) ?? ""
        return decodeEntities(v).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func removeBlocks(_ seg: String, _ cls: String) -> String {
        var result = ""
        var pos = seg.startIndex
        let marker = "<div class=\"\(cls)"
        while pos < seg.endIndex, let r = seg.range(of: marker, range: pos..<seg.endIndex) {
            result += seg[pos..<r.lowerBound]
            let next = balancedDivEnd(seg, r.lowerBound)
            if next <= r.lowerBound {
                pos = seg.endIndex
                break
            }
            pos = next
        }
        if pos < seg.endIndex {
            result += seg[pos...]
        }
        return result
    }

    static func balancedDivEnd(_ s: String, _ start: String.Index) -> String.Index {
        var depth = 0
        guard let re = try? NSRegularExpression(pattern: "<div\\b|</div\\s*>") else { return s.endIndex }
        let ns = s as NSString
        let startUtf16 = start.utf16Offset(in: s)
        guard startUtf16 >= 0, startUtf16 < ns.length else { return s.endIndex }
        let searchRange = NSRange(location: startUtf16, length: ns.length - startUtf16)
        for m in re.matches(in: s, range: searchRange) {
            let v = ns.substring(with: m.range)
            if v.hasPrefix("</") {
                depth -= 1
                if depth <= 0 {
                    let endUtf16 = m.range.location + m.range.length
                    if let range = Range(NSRange(location: endUtf16, length: 0), in: s) {
                        return max(range.lowerBound, s.index(after: start))
                    }
                    return s.endIndex
                }
            } else {
                depth += 1
            }
        }
        return s.endIndex
    }

    static func parseDetail(_ html: String, id: Int) -> DetailParsed? {
        var title = meta(html, "og:title")
        if title.isEmpty, let h = firstGroup("<h1 class=\"titles section-title\">(.*?)</h1>", in: html, dotAll: true) {
            title = collapseSpaces(decodeEntities(replaceRegex("<[^>]*>", in: h, with: " ")))
        }
        if title.isEmpty { return nil }
        let image = meta(html, "og:image")
        let category = decodeEntities(firstGroup("cat-name\"><span[^>]*>([^<]*)", in: html) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let dateBs = decodeEntities(firstGroup("<span class=\"date-line\">\\s*([^<]*?)\\s*</span>", in: html) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        var paragraphs: [String] = []
        if let a = html.range(of: "class=\"editor-box\"") {
            let from = a.lowerBound
            var ends: [String.Index] = []
            for marker in ["published-box", "class=\"comment-box\"", "more-photos-list", "<footer"] {
                if let r = html.range(of: marker, range: from..<html.endIndex) { ends.append(r.lowerBound) }
            }
            var b = ends.min() ?? html.endIndex
            if b > from, let lt = html.range(of: "<", options: .backwards, range: from..<b), lt.lowerBound > from { b = lt.lowerBound }
            var seg = String(html[from..<b])
            if let gt = seg.firstIndex(of: ">") { seg = String(seg[seg.index(after: gt)...]) }
            seg = removeBlocks(seg, "watch-on")
            seg = removeBlocks(seg, "section normal-section bigyaapan-section")
            seg = replaceRegex("<(script|style|iframe)\\b.*?</\\1>", in: seg, with: "", dotAll: true)
            seg = replaceRegex("<br\\s*/?>|</p>|</div>|</h\\d>|</li>|</blockquote>|</figure>|</tr>", in: seg, with: "\n", caseInsensitive: true)
            let text = decodeEntities(replaceRegex("<[^>]*>", in: seg, with: ""))
            for raw in text.split(separator: "\n", omittingEmptySubsequences: false) {
                let p = replaceRegex("[ \\t\\r\\u00a0]+", in: String(raw), with: " ").trimmingCharacters(in: .whitespacesAndNewlines)
                if !p.isEmpty && p != "Watch On" { paragraphs.append(p) }
            }
        }
        return DetailParsed(id: id, title: title, image: image, category: category, dateBs: dateBs, paragraphs: paragraphs)
    }

    static func dateline(_ paragraphs: [String]) -> String {
        guard let first = paragraphs.first else { return "" }
        let m = firstGroup("^\\s*([^।.]{2,30})\\s*[।.]", in: TextNorm.normalize(first)) ?? ""
        return m.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

/// Smart district/province tagging by keyword + dateline (same rules as the offline snapshot builder).
struct Tagger {
    let directory: Directory
    private let provinceKeywords: [(String, [String])] = [
        ("koshi", ["कोशी प्रदेश"]),
        ("madhesh", ["मधेश प्रदेश", "मधेस प्रदेश", "मधेश सरकार", "मधेस"]),
        ("bagmati", ["बागमती प्रदेश", "बागमती सरकार"]),
        ("gandaki", ["गण्डकी प्रदेश", "गण्डकी सरकार"]),
        ("lumbini", ["लुम्बिनी प्रदेश", "लुम्बिनी सरकार"]),
        ("karnali", ["कर्णाली प्रदेश", "कर्णाली सरकार"]),
        ("sudurpashchim", ["सुदूरपश्चिम प्रदेश", "सुदूरपश्चिम सरकार"])
    ]
    private let ktmTitleWords = ["काठमाडौ", "उपत्यका", "ललितपुर", "भक्तपुर"]

    init(_ directory: Directory) { self.directory = directory }

    private func count(_ text: String, _ kw: String) -> Int {
        var c = 0
        var start = text.startIndex
        while let r = text.range(of: kw, range: start..<text.endIndex) {
            c += 1
            start = r.upperBound
        }
        return c
    }

    func tag(title title0: String, paragraphs paragraphs0: [String], provinceSources: Set<String>) -> Tags {
        let title = TextNorm.normalize(title0)
        let paragraphs = paragraphs0.map { TextNorm.normalize($0) }
        let dateline = NewsParser.dateline(paragraphs)
        let lead = paragraphs.prefix(2).joined(separator: " ")
        let full = paragraphs.joined(separator: " ")
        var scores: [String: Int] = [:]
        for d in directory.districts {
            var sc = 0
            for k0 in d.keywords {
                let kw = TextNorm.normalize(k0)
                if kw.isEmpty { continue }
                if title.contains(kw) { sc += 6 }
                if !dateline.isEmpty && dateline.contains(kw) { sc += 8 }
                if lead.contains(kw) { sc += 2 }
                if count(full, kw) >= 2 { sc += 1 }
            }
            if sc > 0 { scores[d.id] = sc }
        }
        let ranked = scores.sorted { a, b in a.value != b.value ? a.value > b.value : a.key < b.key }
        let districts = ranked.filter { $0.value >= 4 }.prefix(4).map { $0.key }
        var provs: [String] = []
        func addProv(_ p: String) { if !provs.contains(p) { provs.append(p) } }
        for k in districts { if let d = directory.districtById[k] { addProv(d.province) } }
        for (pid, kws) in provinceKeywords where kws.contains(where: { title.contains($0) || full.contains($0) }) { addProv(pid) }
        if provinceSources.count == 1 && districts.isEmpty { addProv(provinceSources.first!) }

        let local = districts.filter { $0 != "kathmandu" }
        let national = local.isEmpty && provs.allSatisfy { $0 == "bagmati" } && !ktmTitleWords.contains(where: { title.contains($0) })
        var finalDistricts = districts
        var finalProvs = provs
        if national {
            finalDistricts = districts.filter { $0 != "kathmandu" }
            finalProvs = provs.filter { $0 != "bagmati" }
        } else {
            let titleHasKtm = title.contains("काठमाडौ") || title.contains("उपत्यका")
            if districts.contains("kathmandu") && !titleHasKtm && !local.isEmpty {
                finalDistricts = districts.filter { $0 != "kathmandu" }
            }
        }
        return Tags(districts: finalDistricts, provinces: finalProvs.sorted(), national: national, dateline: dateline)
    }
}
