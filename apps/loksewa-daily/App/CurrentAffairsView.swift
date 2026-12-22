import SwiftUI

struct CurrentAffairsView: View {
    @EnvironmentObject var store: StudyStore
    @State private var selectedCategory: AffairCategory? = nil
    @State private var showSavedOnly = false

    private var lang: AppLanguage { store.language }

    private var filteredItems: [CurrentAffairItem] {
        StudyData.currentAffairs.filter { item in
            let catMatch = (selectedCategory == nil || item.category == selectedCategory)
            let saveMatch = (!showSavedOnly || store.isBookmarked(item.id))
            return catMatch && saveMatch
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    filterBar

                    if filteredItems.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "bookmark.slash")
                                .font(.largeTitle)
                                .foregroundColor(.secondary)
                            Text(
                                lang == .nepali
                                ? "कुनै सुरक्षित समसामयिक सामग्री छैन।"
                                : "No bookmarked current affairs yet."
                            )
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 48)
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredItems) { item in
                                affairCard(item)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: 820)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.warmBg.ignoresSafeArea())
            .navigationTitle(lang == .nepali ? "समसामयिक" : "Current Affairs")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showSavedOnly.toggle()
                    } label: {
                        Image(systemName: showSavedOnly ? "bookmark.fill" : "bookmark")
                            .foregroundColor(Theme.crimson)
                    }
                    .accessibilityLabel(lang == .nepali ? "बुकमार्क मात्र" : "Saved only")
                }
            }
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chipButton(
                    title: lang == .nepali ? "सबै" : "All",
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }

                ForEach(AffairCategory.allCases) { category in
                    chipButton(
                        title: category.title.value(lang),
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = category
                    }
                }
            }
        }
    }

    private func chipButton(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? Theme.crimson : Theme.cardBg)
                .foregroundColor(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func affairCard(_ item: CurrentAffairItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(item.category.title.value(lang), systemImage: item.category.icon)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Theme.crimson.opacity(0.12))
                    .foregroundColor(Theme.crimson)
                    .clipShape(Capsule())

                Text(item.date.value(lang))
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                Button {
                    store.toggleBookmark(item.id)
                } label: {
                    Image(systemName: store.isBookmarked(item.id) ? "bookmark.fill" : "bookmark")
                        .font(.body)
                        .foregroundColor(store.isBookmarked(item.id) ? Theme.gold : .secondary)
                }
                .buttonStyle(.plain)
            }

            Text(item.title.value(lang))
                .font(.headline)
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)

            Text(item.summary.value(lang))
                .font(.subheadline)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .font(.caption)
                    .foregroundColor(Theme.gold)
                    .padding(.top, 2)
                Text(item.examTip.value(lang))
                    .font(.caption.weight(.medium))
                    .foregroundColor(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.gold.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .padding(15)
        .background(Theme.cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
