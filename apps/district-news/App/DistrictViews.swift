import SwiftUI
import UIKit

func provinceColor(_ n: Int) -> Color {
    let colors: [Color] = [
        Color(red: 0.12, green: 0.44, blue: 0.70), Color(red: 0.18, green: 0.55, blue: 0.34), DNTheme.crimson,
        Color(red: 0.48, green: 0.31, blue: 0.70), Color(red: 0.85, green: 0.51, blue: 0.17),
        Color(red: 0.05, green: 0.54, blue: 0.54), Color(red: 0.29, green: 0.36, blue: 0.71)
    ]
    return colors[min(max(n - 1, 0), 6)]
}

struct DistrictsView: View {
    @ObservedObject var store: AppStore
    @State private var query = ""
    @State private var showLimit = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HeaderBar(store: store, title: store.t("७ प्रदेश, ७७ जिल्ला", "7 Provinces, 77 Districts"),
                          subtitle: store.t("जिल्ला छान्नुहोस् · 📌 थिचेर मेरो जिल्लामा राख्नुहोस्", "Pick a district · tap 📌 to pin as My District"))
                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField(store.t("जिल्ला वा सदरमुकाम खोज्नुहोस्", "Search district or headquarters"), text: $query)
                        .autocorrectionDisabled()
                }
                .padding(10).background(DNTheme.card).cornerRadius(12)
                .padding(.horizontal, 12).padding(.vertical, 6)
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 8) {
                        ForEach(store.directory.provinces) { p in
                            let ds = store.directory.districts(of: p.id).filter { $0.matches(query) }
                            if !ds.isEmpty {
                                NavigationLink(value: ProvinceRoute(id: p.id)) {
                                    HStack(spacing: 12) {
                                        Text(TextNorm.num(p.number, store.lang)).font(.title3.bold()).foregroundColor(.white.opacity(0.8))
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(p.name(store.lang)).font(.headline).foregroundColor(.white)
                                            Text(provinceSubtitle(p, districtCount: ds.count))
                                                .font(.caption).foregroundColor(.white.opacity(0.85))
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right").foregroundColor(.white)
                                    }
                                    .padding(.horizontal, 14).padding(.vertical, 10)
                                    .background(provinceColor(p.number))
                                    .cornerRadius(12)
                                }
                                .buttonStyle(.plain)
                                ForEach(Array(stride(from: 0, to: ds.count, by: 2)), id: \.self) { i in
                                    HStack(spacing: 8) {
                                        tile(ds[i])
                                        if i + 1 < ds.count { tile(ds[i + 1]) } else { Color.clear.frame(maxWidth: .infinity) }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 12).padding(.bottom, 16)
                }
                BannerAdContainer()
            }
            .background(DNTheme.background)
            .toolbar(.hidden, for: .navigationBar)
            .dnDestinations(store)
            .alert(store.t("बढीमा ५ जिल्ला मात्र मेरो जिल्लामा राख्न सकिन्छ।", "You can pin up to 5 districts."), isPresented: $showLimit) {
                Button("OK", role: .cancel) {}
            }
        }
    }

    private func provinceSubtitle(_ p: Province, districtCount: Int) -> String {
        let capital: String = store.t("राजधानी: ", "Capital: ") + p.hq(store.lang)
        let districts: String = TextNorm.num(districtCount, store.lang) + store.t(" जिल्ला", " districts")
        let stories: String = TextNorm.num(store.forProvince(p.id).count, store.lang) + store.t(" समाचार", " stories")
        return capital + " · " + districts + " · " + stories
    }

    private func tile(_ d: District) -> some View {
        let count = store.forDistrict(d.id).count
        return HStack(spacing: 4) {
            NavigationLink(value: DistrictRoute(id: d.id)) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(d.name(store.lang)).font(.subheadline.weight(.semibold)).foregroundColor(.primary).lineLimit(1)
                    Text((store.ne ? d.en : d.ne) + (count > 0 ? " · " + TextNorm.num(count, store.lang) + store.t(" समाचार", " news") : ""))
                        .font(.caption).foregroundColor(.secondary).lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            Button(action: { if !store.toggleHome(d.id) { showLimit = true } }) {
                Image(systemName: store.isHome(d.id) ? "pin.fill" : "pin")
                    .foregroundColor(store.isHome(d.id) ? DNTheme.crimson : .secondary)
                    .padding(6)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(store.t("मेरो जिल्ला", "Pin as My District"))
        }
        .padding(.leading, 10).padding(.vertical, 8).padding(.trailing, 4)
        .background(DNTheme.card)
        .cornerRadius(12)
    }
}

struct FactRow: View {
    let label: String
    let value: String
    var body: some View {
        HStack(alignment: .top) {
            Text(label).foregroundColor(.secondary).frame(width: 120, alignment: .leading)
            Text(value).fontWeight(.semibold)
            Spacer()
        }
        .font(.subheadline)
        .padding(.vertical, 2)
    }
}

struct DistrictDetailView: View {
    @ObservedObject var store: AppStore
    let id: String
    @State private var showLimit = false

    var body: some View {
        Group {
            if let d = store.district(id) {
                content(d)
            } else {
                Text(store.t("जिल्ला भेटिएन।", "District not found."))
            }
        }
    }

    private func content(_ d: District) -> some View {
        let p = store.province(d.province)
        let stories = store.forDistrict(d.id)
        let ids = Set(stories.map { $0.id })
        let provStories = p.map { pr in store.forProvince(pr.id).filter { !ids.contains($0.id) } } ?? []
        return ScrollView {
            LazyVStack(alignment: .leading, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(d.ne + " · " + d.en).font(.title2.bold())
                    FactRow(label: store.t("प्रदेश", "Province"), value: p?.name(store.lang) ?? "")
                    FactRow(label: store.t("सदरमुकाम", "Headquarters"), value: d.hq(store.lang))
                    FactRow(label: store.t("स्थानीय तह", "Local levels"), value: TextNorm.num(d.localLevels, store.lang))
                    FactRow(label: store.t("क्षेत्रफल", "Area"), value: TextNorm.num(TextNorm.grouped(d.areaKm2), store.lang) + store.t(" वर्ग कि.मी.", " km²"))
                    if store.isHome(d.id) { TagChip(text: "📌 " + store.t("मेरो जिल्ला", "My District")) }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(DNTheme.card)
                .cornerRadius(14)

                SectionHeader(title: d.name(store.lang) + store.t(" जिल्लाका समाचार", " district news") + " (" + TextNorm.num(stories.count, store.lang) + ")")
                if stories.isEmpty {
                    Text(store.t("यस जिल्लाको छुट्टै समाचार अहिले छैन। तल प्रदेशका समाचार छन्।", "No stories tagged to this district right now. Province stories are below."))
                        .font(.subheadline).foregroundColor(.secondary).padding(.vertical, 8)
                }
                StoryList(store: store, stories: stories)
                if !provStories.isEmpty {
                    SectionHeader(title: (p.map { store.lang == .ne ? $0.ne : $0.en } ?? "") + store.t(" प्रदेशका अन्य समाचार", " Province: more stories"))
                    StoryList(store: store, stories: Array(provStories.prefix(20)))
                }
            }
            .padding(12)
        }
        .background(DNTheme.background)
        .navigationTitle(d.name(store.lang))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { if !store.toggleHome(d.id) { showLimit = true } }) {
                    Image(systemName: store.isHome(d.id) ? "pin.fill" : "pin")
                        .foregroundColor(store.isHome(d.id) ? DNTheme.crimson : .primary)
                }
                .accessibilityLabel(store.t("मेरो जिल्ला", "My District"))
            }
        }
        .alert(store.t("बढीमा ५ जिल्ला मात्र मेरो जिल्लामा राख्न सकिन्छ।", "You can pin up to 5 districts."), isPresented: $showLimit) {
            Button("OK", role: .cancel) {}
        }
    }
}

struct ProvinceDetailView: View {
    @ObservedObject var store: AppStore
    let id: String

    var body: some View {
        Group {
            if let p = store.province(id) { content(p) } else { Text("—") }
        }
    }

    private func content(_ p: Province) -> some View {
        let ds = store.directory.districts(of: p.id)
        let stories = store.forProvince(p.id)
        return ScrollView {
            LazyVStack(alignment: .leading, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    FactRow(label: store.t("प्रदेश राजधानी", "Capital"), value: p.hq(store.lang))
                    FactRow(label: store.t("जिल्ला संख्या", "Districts"), value: TextNorm.num(p.districts.count, store.lang))
                    FactRow(label: store.t("स्थानीय तह", "Local levels"), value: TextNorm.num(ds.reduce(0) { $0 + $1.localLevels }, store.lang))
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 6)], spacing: 6) {
                        ForEach(ds) { d in
                            NavigationLink(value: DistrictRoute(id: d.id)) {
                                Text(d.name(store.lang)).font(.caption).foregroundColor(.primary).lineLimit(1)
                                    .frame(maxWidth: .infinity).padding(.vertical, 6)
                                    .background(Color(UIColor.tertiarySystemFill)).cornerRadius(8)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.top, 6)
                }
                .padding(14)
                .background(DNTheme.card)
                .cornerRadius(14)
                SectionHeader(title: store.t("प्रदेश समाचार", "Province news") + " (" + TextNorm.num(stories.count, store.lang) + ")")
                if stories.isEmpty {
                    Text(store.t("यस प्रदेशका समाचार अहिले छैनन्।", "No stories for this province right now.")).foregroundColor(.secondary)
                }
                StoryList(store: store, stories: stories)
            }
            .padding(12)
        }
        .background(DNTheme.background)
        .navigationTitle(p.name(store.lang))
        .navigationBarTitleDisplayMode(.inline)
    }
}
