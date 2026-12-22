import SwiftUI
import UIKit

// MARK: navigation routes
struct StoryRoute: Hashable { let id: Int }
struct DistrictRoute: Hashable { let id: String }
struct ProvinceRoute: Hashable { let id: String }

extension View {
    func dnDestinations(_ store: AppStore) -> some View {
        self.navigationDestination(for: StoryRoute.self) { ReaderView(store: store, id: $0.id) }
            .navigationDestination(for: DistrictRoute.self) { DistrictDetailView(store: store, id: $0.id) }
            .navigationDestination(for: ProvinceRoute.self) { ProvinceDetailView(store: store, id: $0.id) }
    }
}

// MARK: images
final class ImageLoaderCache {
    static let shared = NSCache<NSString, UIImage>()
}

struct StoryImage: View {
    let url: String
    var video: Bool = false
    @State private var image: UIImage? = nil

    var body: some View {
        ZStack {
            LinearGradient(colors: [DNTheme.navy, Color(red: 0.16, green: 0.27, blue: 0.47)], startPoint: .topLeading, endPoint: .bottomTrailing)
            if let img = image {
                Image(uiImage: img).resizable().scaledToFill()
            } else {
                Text("सिधाकुरा").font(.caption.bold()).foregroundColor(.white.opacity(0.85))
            }
            if video {
                Image(systemName: "play.circle.fill").font(.title).foregroundColor(.white)
            }
        }
        .clipped()
        .task(id: url) { await load() }
    }

    private func load() async {
        guard url.hasPrefix("http"), let u = URL(string: url) else { return }
        if let cached = ImageLoaderCache.shared.object(forKey: url as NSString) { image = cached; return }
        var req = URLRequest(url: u, timeoutInterval: 12)
        req.setValue("Mozilla/5.0 DistrictNewsDigest/1.0", forHTTPHeaderField: "User-Agent")
        if let (data, _) = try? await URLSession.shared.data(for: req), let img = UIImage(data: data) {
            ImageLoaderCache.shared.setObject(img, forKey: url as NSString)
            image = img
        }
    }
}

// MARK: small components
struct TagChip: View {
    let text: String
    var color: Color = DNTheme.crimson
    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .lineLimit(1)
            .padding(.horizontal, 7).padding(.vertical, 2)
            .background(color.opacity(0.12))
            .foregroundColor(color)
            .cornerRadius(6)
    }
}

@MainActor
func storyTags(_ store: AppStore, _ s: Story) -> [(String, String?)] {
    var out: [(String, String?)] = []
    for id in s.districts.prefix(2) { if let d = store.district(id) { out.append((d.name(store.lang), id)) } }
    if s.districts.isEmpty {
        for id in s.provinces.prefix(2) { if let p = store.province(id) { out.append((p.name(store.lang), nil)) } }
    }
    if out.isEmpty { out.append((store.t("राष्ट्रिय", "National"), nil)) }
    return out
}

struct TagRow: View {
    @ObservedObject var store: AppStore
    let story: Story
    var body: some View {
        HStack(spacing: 6) {
            ForEach(Array(storyTags(store, story).enumerated()), id: \.offset) { _, tag in
                if let did = tag.1 {
                    NavigationLink(value: DistrictRoute(id: did)) { TagChip(text: tag.0) }.buttonStyle(.plain)
                } else {
                    TagChip(text: tag.0, color: DNTheme.navy == DNTheme.navy ? Color.accentColor : .blue)
                }
            }
            if store.isSaved(story.id) {
                Image(systemName: "star.fill").font(.caption).foregroundColor(DNTheme.gold)
            }
        }
    }
}

struct MetaLine: View {
    @ObservedObject var store: AppStore
    let story: Story
    var body: some View {
        Text([TextNorm.num(story.dateBs, store.lang), "sidhakura.com"].filter { !$0.isEmpty }.joined(separator: "  ·  "))
            .font(.caption).foregroundColor(.secondary).lineLimit(1)
    }
}

struct StoryRow: View {
    @ObservedObject var store: AppStore
    let story: Story
    var body: some View {
        let scale = store.fontSize.scale
        let read = store.readIds.contains(story.id)
        NavigationLink(value: StoryRoute(id: story.id)) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 5) {
                    TagRow(store: store, story: story)
                    Text(story.title)
                        .font(.system(size: 16 * scale, weight: .semibold))
                        .lineSpacing(3 * scale)
                        .foregroundColor(read ? .secondary : .primary)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                    MetaLine(store: store, story: story)
                }
                Spacer(minLength: 0)
                StoryImage(url: story.image, video: story.video)
                    .frame(width: 104, height: 78)
                    .cornerRadius(10)
            }
            .padding(10)
            .background(DNTheme.card)
            .cornerRadius(14)
        }
        .buttonStyle(.plain)
    }
}

struct FeaturedStoryCard: View {
    @ObservedObject var store: AppStore
    let story: Story
    var body: some View {
        let scale = store.fontSize.scale
        NavigationLink(value: StoryRoute(id: story.id)) {
            VStack(alignment: .leading, spacing: 0) {
                StoryImage(url: story.image, video: story.video)
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .frame(maxWidth: .infinity)
                VStack(alignment: .leading, spacing: 6) {
                    TagRow(store: store, story: story)
                    Text(story.title)
                        .font(.system(size: 20 * scale, weight: .bold))
                        .lineSpacing(4 * scale)
                        .foregroundColor(.primary)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                    if !story.summary.isEmpty {
                        Text(story.summary).font(.subheadline).foregroundColor(.secondary).lineLimit(2).multilineTextAlignment(.leading)
                    }
                    MetaLine(store: store, story: story)
                }
                .padding(12)
            }
            .background(DNTheme.card)
            .cornerRadius(14)
        }
        .buttonStyle(.plain)
    }
}

struct SectionHeader: View {
    let title: String
    var body: some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2).fill(DNTheme.crimson).frame(width: 4, height: 18)
            Text(title).font(.headline)
            Spacer()
        }
        .padding(.top, 8)
    }
}

struct StoryList: View {
    @ObservedObject var store: AppStore
    let stories: [Story]
    var featuredFirst = false
    var body: some View {
        if featuredFirst, let first = stories.first {
            FeaturedStoryCard(store: store, story: first)
            ForEach(stories.dropFirst()) { s in StoryRow(store: store, story: s) }
        } else {
            ForEach(stories) { s in StoryRow(store: store, story: s) }
        }
    }
}

struct SourceFooter: View {
    @ObservedObject var store: AppStore
    var body: some View {
        Text(store.t("स्रोत: सिधाकुरा · sidhakura.com", "Source: Sidhakura · sidhakura.com"))
            .font(.caption).foregroundColor(.secondary)
            .frame(maxWidth: .infinity).padding(.vertical, 12)
    }
}

struct HeaderBar: View {
    @ObservedObject var store: AppStore
    let title: String
    var subtitle: String? = nil
    var showRefresh = false
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.title3.bold()).foregroundColor(.white)
                Text(subtitle ?? store.statusText()).font(.caption).foregroundColor(.white.opacity(0.75))
            }
            Spacer()
            Button(action: { store.toggleLang() }) {
                Text(store.ne ? "EN" : "नेपाली").font(.subheadline.bold()).foregroundColor(.white)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(DNTheme.crimson).cornerRadius(8)
            }
            .accessibilityIdentifier("lang_toggle")
            if showRefresh {
                Button(action: { Task { await store.refresh() } }) {
                    if store.refreshing { ProgressView().tint(.white) }
                    else { Image(systemName: "arrow.clockwise").foregroundColor(.white) }
                }
                .padding(.leading, 6)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .background(DNTheme.navy)
    }
}

struct FlowChips<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) { content }.padding(.horizontal, 12).padding(.vertical, 6)
        }
    }
}

struct ChipButton: View {
    let title: String
    let selected: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(.subheadline.weight(selected ? .bold : .regular))
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(selected ? DNTheme.navy : Color(UIColor.tertiarySystemFill))
                .foregroundColor(selected ? .white : .primary)
                .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}

// MARK: Digest
struct DigestView: View {
    @ObservedObject var store: AppStore
    @Binding var tab: Int
    @State private var filter: String? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HeaderBar(store: store, title: store.t("जिल्ला समाचार डाइजेस्ट", "District News Digest"), showRefresh: true)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ChipButton(title: store.t("मेरो डाइजेस्ट", "My Digest"), selected: filter == nil) { filter = nil }
                        ForEach(store.homeDistricts, id: \.self) { id in
                            if let d = store.district(id) {
                                ChipButton(title: d.name(store.lang), selected: filter == id) { filter = id }
                            }
                        }
                        ChipButton(title: store.t("राष्ट्रिय", "National"), selected: filter == "national") { filter = "national" }
                        Button(action: { tab = 2 }) {
                            Label(store.t("मेरो जिल्ला", "My District"), systemImage: "plus").font(.subheadline)
                                .padding(.horizontal, 10).padding(.vertical, 6)
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.secondary.opacity(0.5)))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 12).padding(.vertical, 8)
                }
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 8) {
                        if store.homeDistricts.isEmpty && filter == nil {
                            Button(action: { tab = 2 }) {
                                HStack(spacing: 10) {
                                    Text("📍").font(.title3)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(store.t("मेरो जिल्ला छान्नुहोस्", "Pin your home districts")).font(.subheadline.bold())
                                        Text(store.t("१–५ जिल्ला छान्नुहोस्, बिहानको डाइजेस्ट तपाईंको जिल्लाबाट सुरु हुन्छ।", "Choose 1–5 districts and your Morning Digest starts with them."))
                                            .font(.caption)
                                    }
                                    Spacer()
                                }
                                .padding(12)
                                .background(DNTheme.crimson.opacity(0.1))
                                .cornerRadius(12)
                            }
                            .buttonStyle(.plain)
                        }
                        if filter == nil && !store.homeDistricts.isEmpty {
                            SectionHeader(title: store.t("बिहानको डाइजेस्ट", "Morning Digest") + " · " + store.homeDistricts.compactMap { store.district($0)?.name(store.lang) }.joined(separator: ", "))
                        } else if let f = filter, f != "national", let d = store.district(f) {
                            SectionHeader(title: d.name(store.lang) + store.t(" जिल्लाका समाचार", " district news"))
                        }
                        if list.isEmpty {
                            Text(store.t("यो जिल्लाको समाचार अहिले छैन। प्रदेशका समाचार तल छन्।", "No stories for this district right now. Province stories are below."))
                                .font(.subheadline).foregroundColor(.secondary).padding(.vertical, 16)
                            if let f = filter, let d = store.district(f), let p = store.province(d.province) {
                                SectionHeader(title: p.name(store.lang))
                                StoryList(store: store, stories: store.forProvince(p.id))
                            }
                        } else {
                            StoryList(store: store, stories: list, featuredFirst: true)
                        }
                        SourceFooter(store: store)
                    }
                    .padding(.horizontal, 12)
                }
                .refreshable { await store.refresh() }
                BannerAdContainer()
            }
            .background(DNTheme.background)
            .toolbar(.hidden, for: .navigationBar)
            .dnDestinations(store)
        }
    }

    private var list: [Story] {
        if filter == "national" { return store.stories.filter { $0.national } }
        if let f = filter { return store.forDistrict(f) }
        return store.morningDigest()
    }
}

// MARK: Latest
struct LatestView: View {
    @ObservedObject var store: AppStore
    @State private var province: String? = nil
    @State private var query = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HeaderBar(store: store, title: store.t("ताजा समाचार", "Latest News"), showRefresh: true)
                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField(store.t("समाचार वा जिल्ला खोज्नुहोस्", "Search news or district"), text: $query)
                        .autocorrectionDisabled()
                }
                .padding(10).background(DNTheme.card).cornerRadius(12)
                .padding(.horizontal, 12).padding(.vertical, 6)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ChipButton(title: store.t("सबै", "All"), selected: province == nil) { province = nil }
                        ForEach(store.directory.provinces) { p in
                            ChipButton(title: store.lang == .ne ? p.ne : p.en, selected: province == p.id) { province = p.id }
                        }
                    }
                    .padding(.horizontal, 12)
                }
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: store.t("समाचार", "Stories") + " (" + TextNorm.num(list.count, store.lang) + ")")
                        if list.isEmpty {
                            Text(store.t("कुनै समाचार भेटिएन।", "No stories found.")).foregroundColor(.secondary).padding()
                        }
                        StoryList(store: store, stories: list)
                        SourceFooter(store: store)
                    }
                    .padding(.horizontal, 12)
                }
                .refreshable { await store.refresh() }
                BannerAdContainer()
            }
            .background(DNTheme.background)
            .toolbar(.hidden, for: .navigationBar)
            .dnDestinations(store)
        }
    }

    private var list: [Story] {
        let base = query.trimmingCharacters(in: .whitespaces).isEmpty ? store.stories : store.search(query)
        if let p = province { return base.filter { $0.provinces.contains(p) } }
        return base
    }
}

// MARK: Saved
struct SavedView: View {
    @ObservedObject var store: AppStore
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HeaderBar(store: store, title: store.t("सुरक्षित समाचार", "Saved Articles"),
                          subtitle: store.t("अफलाइन पढ्न सुरक्षित गरिएका", "Saved for offline reading") + " · " + TextNorm.num(store.savedIds.count, store.lang))
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 8) {
                        if store.savedIds.isEmpty {
                            Text(store.t("कुनै समाचार सुरक्षित गरिएको छैन। समाचार खोलेर ★ थिच्नुहोस्, अफलाइन पढ्न सकिन्छ।", "Nothing saved yet. Open a story and tap ★ to read it offline."))
                                .font(.subheadline).foregroundColor(.secondary).padding(.vertical, 24)
                                .frame(maxWidth: .infinity)
                        }
                        StoryList(store: store, stories: store.savedList())
                    }
                    .padding(.horizontal, 12).padding(.top, 8)
                }
                BannerAdContainer()
            }
            .background(DNTheme.background)
            .toolbar(.hidden, for: .navigationBar)
            .dnDestinations(store)
        }
    }
}
