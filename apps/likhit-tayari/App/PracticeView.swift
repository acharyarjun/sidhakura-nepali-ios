import SwiftUI

struct PracticeView: View {
    @EnvironmentObject var store: AppStore
    @State private var index: Int = 0
    @State private var selectedOption: Int? = nil

    private var filtered: [Question] {
        let base = store.trackQuestions
        switch store.practiceMode {
        case "bookmarks": return base.filter { store.bookmarkedIds.contains($0.id) }
        case "weak": return base.filter { store.weakIds.contains($0.id) }
        case "all": return base
        default: return base.filter { $0.topic == store.practiceMode }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterStrip
                if filtered.isEmpty {
                    emptyView
                } else {
                    let safeIdx = min(max(0, index), filtered.count - 1)
                    let q = filtered[safeIdx]
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                Text(store.lang == .ne ? "प्रश्न \(safeIdx + 1) / \(filtered.count)" : "Question \(safeIdx + 1) of \(filtered.count)")
                                    .font(.subheadline.bold())
                                    .foregroundColor(LikhitTheme.roadNavy)
                                Spacer()
                                Button(action: { store.toggleBookmark(q.id) }) {
                                    Image(systemName: store.bookmarkedIds.contains(q.id) ? "bookmark.fill" : "bookmark")
                                        .foregroundColor(LikhitTheme.amber)
                                        .font(.title3)
                                }
                            }

                            Text(q.text(store.lang))
                                .font(.headline)
                                .padding(16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(.secondarySystemGroupedBackground))
                                .cornerRadius(16)

                            let opts = q.options(store.lang)
                            let labels = ["A", "B", "C", "D"]
                            ForEach(0..<opts.count, id: \.self) { optIdx in
                                optionRow(q: q, optIdx: optIdx, label: labels[optIdx], text: opts[optIdx])
                            }

                            if selectedOption != nil {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(store.lang == .ne ? "व्याख्या (Explanation)" : "Explanation")
                                        .font(.caption.bold())
                                        .foregroundColor(LikhitTheme.emerald)
                                    Text(q.explanation(store.lang))
                                        .font(.subheadline)
                                }
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(LikhitTheme.emerald.opacity(0.12))
                                .cornerRadius(14)
                            }
                        }
                        .padding()
                        .frame(maxWidth: 760)
                        .frame(maxWidth: .infinity)
                    }

                    HStack(spacing: 12) {
                        Button(action: {
                            if safeIdx > 0 { index = safeIdx - 1; selectedOption = nil }
                        }) {
                            Text(store.lang == .ne ? "अघिल्लो" : "Previous")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color(.secondarySystemGroupedBackground))
                                .cornerRadius(12)
                        }
                        .disabled(safeIdx == 0)

                        Button(action: {
                            if safeIdx < filtered.count - 1 { index = safeIdx + 1; selectedOption = nil }
                        }) {
                            Text(store.lang == .ne ? "अर्को प्रश्न" : "Next")
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(safeIdx < filtered.count - 1 ? LikhitTheme.roadNavy : Color.gray)
                                .cornerRadius(12)
                        }
                        .disabled(safeIdx >= filtered.count - 1)
                    }
                    .padding()
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(store.lang == .ne ? "प्रश्न अभ्यास" : "Topic Practice")
            .onChange(of: store.practiceMode) { _ in
                index = 0
                selectedOption = nil
            }
        }
    }

    private var filterStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip("all", store.lang == .ne ? "सबै" : "All")
                chip("bookmarks", store.lang == .ne ? "बुकमार्क (\(store.bookmarkedIds.count))" : "Saved (\(store.bookmarkedIds.count))")
                chip("weak", store.lang == .ne ? "कमजोर (\(store.weakIds.count))" : "Weak (\(store.weakIds.count))")
                ForEach(TopicType.allCases) { t in
                    chip(t.rawValue, t.title(store.lang))
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
    }

    private func chip(_ key: String, _ title: String) -> some View {
        let active = store.practiceMode == key
        return Button(action: { store.practiceMode = key }) {
            Text(title)
                .font(.caption.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(active ? LikhitTheme.roadNavy : Color(.secondarySystemGroupedBackground))
                .foregroundColor(active ? .white : .primary)
                .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }

    private func optionRow(q: Question, optIdx: Int, label: String, text: String) -> some View {
        let revealed = selectedOption != nil
        let isCorrect = optIdx == q.correctIndex
        let isSelected = selectedOption == optIdx
        let bg: Color = {
            if revealed && isCorrect { return LikhitTheme.emerald.opacity(0.15) }
            if revealed && isSelected && !isCorrect { return LikhitTheme.crimson.opacity(0.15) }
            return Color(.secondarySystemGroupedBackground)
        }()
        let border: Color = {
            if revealed && isCorrect { return LikhitTheme.emerald }
            if revealed && isSelected && !isCorrect { return LikhitTheme.crimson }
            return Color.clear
        }()

        return Button(action: {
            guard selectedOption == nil else { return }
            selectedOption = optIdx
            store.recordAnswer(questionId: q.id, correct: optIdx == q.correctIndex)
        }) {
            HStack(spacing: 12) {
                Text(label)
                    .font(.subheadline.bold())
                    .frame(width: 30, height: 30)
                    .background(revealed && isCorrect ? LikhitTheme.emerald : (revealed && isSelected ? LikhitTheme.crimson : Color(.tertiarySystemFill)))
                    .foregroundColor(revealed && (isCorrect || isSelected) ? .white : .primary)
                    .cornerRadius(8)
                Text(text)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
                Spacer()
            }
            .padding(12)
            .background(bg)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(border, lineWidth: 2))
            .cornerRadius(14)
        }
        .buttonStyle(.plain)
    }

    private var emptyView: some View {
        VStack(spacing: 10) {
            Spacer()
            Image(systemName: "checkmark.circle").font(.system(size: 48)).foregroundColor(LikhitTheme.emerald)
            Text(store.lang == .ne ? "यस खण्डमा प्रश्न छैन" : "No questions here yet").font(.headline)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}
