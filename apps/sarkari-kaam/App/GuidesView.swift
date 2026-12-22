import SwiftUI

struct GuidesView: View {
    @EnvironmentObject var store: AppStore
    @State private var searchText = ""
    @State private var selectedCategory: ServiceCategory = .all

    private var filteredServices: [GovService] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return ServiceData.allServices.filter { svc in
            let catOk = selectedCategory == .all || svc.category == selectedCategory
            if !catOk { return false }
            if q.isEmpty { return true }
            return svc.title.en.lowercased().contains(q)
                || svc.title.ne.lowercased().contains(q)
                || svc.subtitle.en.lowercased().contains(q)
                || svc.subtitle.ne.lowercased().contains(q)
                || svc.summary.en.lowercased().contains(q)
                || svc.documents.contains { $0.title.en.lowercased().contains(q) || $0.title.ne.lowercased().contains(q) }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 14) {
                    // Prominent independent guide disclaimer banner
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(SKTheme.crimson)
                            .padding(.top, 2)
                        Text(store.language == .ne
                             ? "स्वतन्त्र जानकारीमूलक गाइड (सिधाकुरा मिडिया नेटवर्क)। नेपाल सरकारसँग आबद्ध छैन — आधिकारिक .gov.np स्रोत भित्रै दिइएको छ।"
                             : "Independent informational guide by Sidhakura Media Network. Not affiliated with the Government of Nepal. Official .gov.np sources cited inside.")
                            .font(.caption)
                            .foregroundColor(.primary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(SKTheme.crimson.opacity(0.10))
                    .cornerRadius(12)

                    // Category filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(ServiceCategory.allCases) { cat in
                                Button {
                                    selectedCategory = cat
                                } label: {
                                    Text(cat.label(store.language))
                                        .font(.subheadline.weight(.semibold))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(selectedCategory == cat ? SKTheme.indigo : SKTheme.cardBg)
                                        .foregroundColor(selectedCategory == cat ? .white : .primary)
                                        .cornerRadius(20)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    Text(store.language == .ne
                         ? "उपलब्ध सरकारी सेवा गाइड (\(filteredServices.count))"
                         : "Nepal Government Service Guides (\(filteredServices.count))")
                        .font(.headline)

                    ForEach(filteredServices) { svc in
                        NavigationLink(value: svc) {
                            ServiceRowCard(service: svc)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("service_row_\(svc.id)")
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(store.language == .ne ? "सरकारी काम गाइड" : "Sarkari Kaam Guide")
            .searchable(
                text: $searchText,
                prompt: store.language == .ne
                    ? "सेवा खोज्नुहोस् (राहदानी, नागरिकता, PAN...)"
                    : "Search services (Passport, Citizenship, PAN...)"
            )
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        store.toggleLanguage()
                    } label: {
                        Text(store.language == .ne ? "EN" : "नेपाली")
                            .font(.subheadline.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(SKTheme.indigo.opacity(0.14))
                            .cornerRadius(8)
                    }
                    .accessibilityIdentifier("language_toggle")
                }
            }
            .navigationDestination(for: GovService.self) { svc in
                ServiceDetailView(service: svc)
            }
        }
    }
}

struct ServiceRowCard: View {
    @EnvironmentObject var store: AppStore
    let service: GovService

    var body: some View {
        let done = store.checkedCount(for: service)
        let total = service.documents.count
        let progress = store.progress(for: service)

        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(SKTheme.indigo.opacity(0.12))
                        .frame(width: 44, height: 44)
                    Image(systemName: service.sfSymbol)
                        .foregroundColor(SKTheme.indigo)
                        .font(.system(size: 19, weight: .semibold))
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(service.title.get(store.language))
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(2)
                    Text(service.subtitle.get(store.language))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                Button {
                    store.toggleBookmark(service.id)
                } label: {
                    Image(systemName: store.isBookmarked(service.id) ? "bookmark.fill" : "bookmark")
                        .foregroundColor(store.isBookmarked(service.id) ? SKTheme.crimson : .secondary)
                        .padding(6)
                }
                .buttonStyle(.plain)
            }

            HStack {
                Text(store.language == .ne
                     ? "कागजात: \(done)/\(total) तयार"
                     : "Docs: \(done)/\(total) ready")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(done == total && total > 0 ? SKTheme.green : SKTheme.indigo)
                Spacer()
                Text(service.timeline.get(store.language))
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            if done > 0 {
                ProgressView(value: progress)
                    .tint(done == total ? SKTheme.green : SKTheme.indigo)
            }
        }
        .padding(14)
        .background(SKTheme.cardBg)
        .cornerRadius(16)
    }
}
