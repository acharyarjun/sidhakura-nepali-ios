import SwiftUI

struct LearnView: View {
    @Binding var selectedSubTab: LearnSubTab
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var speech: SpeechService

    @State private var selectedHangulCategory: HangulCategory = .basicConsonants
    @State private var selectedHangulItem: HangulItem? = ContentRepository.hangulItems.first

    @State private var selectedVocabCategory: VocabCategory = .all
    @State private var flashcardIndex: Int = 0
    @State private var showMeaning: Bool = true
    @State private var showListMode: Bool = false

    private var filteredHangul: [HangulItem] {
        ContentRepository.hangulItems.filter { $0.category == selectedHangulCategory }
    }

    private var filteredVocab: [VocabWord] {
        if selectedVocabCategory == .all {
            return ContentRepository.vocabWords
        }
        return ContentRepository.vocabWords.filter { $0.category == selectedVocabCategory }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Section", selection: $selectedSubTab) {
                    Text("हङ्गुल आधार (Hangul)").tag(LearnSubTab.hangul)
                    Text("शब्दावली (Vocab)").tag(LearnSubTab.vocab)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(AppTheme.surface)

                ScrollView {
                    VStack(spacing: 16) {
                        if selectedSubTab == .hangul {
                            hangulSection
                        } else {
                            vocabSection
                        }
                        BannerAdView()
                    }
                    .padding(16)
                    .adaptiveContentWidth()
                }
                .background(AppTheme.background.ignoresSafeArea())
            }
            .navigationTitle(progress.preferEnglishPrimary ? "Learn Korean" : "सिक्नुहोस्")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Hangul Basics
    private var hangulSection: some View {
        VStack(spacing: 14) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(HangulCategory.allCases) { category in
                        let isSelected = selectedHangulCategory == category
                        Button {
                            selectedHangulCategory = category
                            selectedHangulItem = ContentRepository.hangulItems.first { $0.category == category }
                        } label: {
                            Text(category.rawValue)
                                .font(.caption.weight(.semibold))
                                .foregroundColor(isSelected ? .white : AppTheme.navy)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(isSelected ? AppTheme.navy : AppTheme.surface)
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule().stroke(AppTheme.border, lineWidth: isSelected ? 0 : 1)
                                )
                        }
                    }
                }
            }

            if let item = selectedHangulItem {
                VStack(spacing: 10) {
                    HStack(alignment: .center, spacing: 16) {
                        Text(item.character)
                            .font(.system(size: 56, weight: .bold))
                            .foregroundColor(AppTheme.navy)
                            .frame(width: 84, height: 84)
                            .background(AppTheme.gold.opacity(0.18))
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(item.nameKorean)  •  \(item.romanization)")
                                .font(.headline)
                                .foregroundColor(AppTheme.textPrimary)
                            Text("नेपाली उच्चारण: \(item.nepaliSound)")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(AppTheme.teal)
                            Text("उदाहरण: \(item.exampleKorean) (\(item.exampleRomanization))")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textPrimary)
                            Text("\(item.exampleNepali) — \(item.exampleEnglish)")
                                .font(.caption)
                                .foregroundColor(AppTheme.textSecondary)
                        }
                        Spacer()
                    }

                    HStack(spacing: 10) {
                        Button {
                            speech.speakKorean(item.nameKorean)
                        } label: {
                            Label("अक्षर सुन्नुहोस्", systemImage: "speaker.wave.2.fill")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(AppTheme.navy)
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }

                        Button {
                            speech.speakKorean(item.exampleKorean, slow: true)
                        } label: {
                            Label("शब्द सुन्नुहोस्", systemImage: "tortoise.fill")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(AppTheme.teal)
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                }
                .appCard(padding: 16)
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 98), spacing: 10)], spacing: 10) {
                ForEach(filteredHangul) { item in
                    let isSelected = selectedHangulItem?.id == item.id
                    Button {
                        selectedHangulItem = item
                        speech.speakKorean(item.exampleKorean)
                    } label: {
                        VStack(spacing: 6) {
                            Text(item.character)
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(isSelected ? .white : AppTheme.navy)
                            Text(item.nepaliSound)
                                .font(.caption.weight(.semibold))
                                .foregroundColor(isSelected ? AppTheme.gold : AppTheme.teal)
                                .lineLimit(1)
                            Text(item.romanization)
                                .font(.caption2)
                                .foregroundColor(isSelected ? Color.white.opacity(0.85) : AppTheme.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(isSelected ? AppTheme.navy : AppTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(isSelected ? AppTheme.gold : AppTheme.border, lineWidth: isSelected ? 2 : 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Vocabulary Flashcards
    private var vocabSection: some View {
        VStack(spacing: 14) {
            HStack {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(VocabCategory.allCases) { category in
                            let isSelected = selectedVocabCategory == category
                            Button {
                                selectedVocabCategory = category
                                flashcardIndex = 0
                            } label: {
                                Text(category.rawValue)
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(isSelected ? .white : AppTheme.navy)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(isSelected ? AppTheme.navy : AppTheme.surface)
                                    .clipShape(Capsule())
                                    .overlay(
                                        Capsule().stroke(AppTheme.border, lineWidth: isSelected ? 0 : 1)
                                    )
                            }
                        }
                    }
                }

                Button {
                    showListMode.toggle()
                } label: {
                    Image(systemName: showListMode ? "rectangle.portrait.on.rectangle.portrait.fill" : "list.bullet")
                        .font(.subheadline.bold())
                        .foregroundColor(AppTheme.navy)
                        .padding(9)
                        .background(AppTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppTheme.border, lineWidth: 1))
                }
            }

            if showListMode {
                LazyVStack(spacing: 10) {
                    ForEach(filteredVocab) { word in
                        VocabRowCard(word: word)
                    }
                }
            } else if !filteredVocab.isEmpty {
                let safeIndex = min(flashcardIndex, filteredVocab.count - 1)
                let word = filteredVocab[safeIndex]
                let isLearned = progress.learnedWordIDs.contains(word.id)
                let isWeak = progress.weakWordIDs.contains(word.id)

                VStack(spacing: 14) {
                    HStack {
                        Text(word.category.rawValue)
                            .font(.caption.bold())
                            .foregroundColor(AppTheme.teal)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(AppTheme.teal.opacity(0.12))
                            .clipShape(Capsule())

                        Spacer()

                        Text("\(safeIndex + 1) / \(filteredVocab.count)")
                            .font(.caption.bold())
                            .foregroundColor(AppTheme.textSecondary)
                    }

                    Text(word.korean)
                        .font(.system(size: 44, weight: .bold))
                        .foregroundColor(AppTheme.navy)
                        .multilineTextAlignment(.center)
                        .padding(.top, 6)

                    Text(word.romanization)
                        .font(.title3.weight(.medium))
                        .foregroundColor(AppTheme.textSecondary)

                    HStack(spacing: 10) {
                        Button {
                            speech.speakKorean(word.korean, slow: false)
                        } label: {
                            Label("सुन्नुहोस् (Listen)", systemImage: "speaker.wave.2.fill")
                                .font(.subheadline.weight(.semibold))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(AppTheme.navy)
                                .foregroundColor(.white)
                                .clipShape(Capsule())
                        }

                        Button {
                            speech.speakKorean(word.korean, slow: true)
                        } label: {
                            Label("बिस्तारै (Slow)", systemImage: "tortoise.fill")
                                .font(.subheadline.weight(.semibold))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(AppTheme.gold.opacity(0.22))
                                .foregroundColor(AppTheme.navy)
                                .clipShape(Capsule())
                        }
                    }

                    Divider()

                    if showMeaning {
                        VStack(spacing: 6) {
                            Text(word.nepali)
                                .font(.title2.bold())
                                .foregroundColor(AppTheme.textPrimary)
                            Text(word.english)
                                .font(.headline)
                                .foregroundColor(AppTheme.teal)

                            VStack(spacing: 4) {
                                Text(word.exampleKorean)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(AppTheme.navy)
                                Text(word.exampleNepali)
                                    .font(.caption)
                                    .foregroundColor(AppTheme.textSecondary)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity)
                            .background(AppTheme.background)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .padding(.top, 4)
                            .onTapGesture {
                                speech.speakKorean(word.exampleKorean)
                            }
                        }
                    } else {
                        Button {
                            withAnimation { showMeaning = true }
                        } label: {
                            Text("अर्थ हेर्नुहोस् / Tap to Show Meaning")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(AppTheme.navy)
                                .padding(.vertical, 14)
                                .frame(maxWidth: .infinity)
                                .background(AppTheme.background)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }

                    // Mark Know It / Review Again
                    HStack(spacing: 10) {
                        Button {
                            progress.markWordForReview(word.id)
                            advanceFlashcard()
                        } label: {
                            Label(isWeak ? "दोहोर्याउने सूचीमा" : "दोहोर्याउने (Review)", systemImage: "arrow.counterclockwise")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(AppTheme.gold.opacity(0.2))
                                .foregroundColor(AppTheme.navy)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }

                        Button {
                            progress.markWordLearned(word.id)
                            advanceFlashcard()
                        } label: {
                            Label(isLearned ? "सिकिसकेको ✓" : "सिकेँ (Know It)", systemImage: "checkmark.circle.fill")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(AppTheme.success)
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }

                    HStack {
                        Button {
                            flashcardIndex = (safeIndex - 1 + filteredVocab.count) % filteredVocab.count
                        } label: {
                            Label("अघिल्लो", systemImage: "chevron.left")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(AppTheme.navy)
                        }
                        Spacer()
                        Button {
                            withAnimation { showMeaning.toggle() }
                        } label: {
                            Text(showMeaning ? "अर्थ लुकाउनुहोस्" : "अर्थ देखाउनुहोस्")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                        Spacer()
                        Button {
                            advanceFlashcard()
                        } label: {
                            Label("अर्को", systemImage: "chevron.right")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(AppTheme.navy)
                        }
                    }
                    .padding(.top, 4)
                }
                .appCard(padding: 18)
            }
        }
    }

    private func advanceFlashcard() {
        guard !filteredVocab.isEmpty else { return }
        flashcardIndex = (flashcardIndex + 1) % filteredVocab.count
    }
}

private struct VocabRowCard: View {
    let word: VocabWord
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var speech: SpeechService

    var body: some View {
        HStack(spacing: 12) {
            Button {
                speech.speakKorean(word.korean)
            } label: {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(AppTheme.navy)
                    .clipShape(Circle())
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(word.korean)
                        .font(.headline)
                        .foregroundColor(AppTheme.navy)
                    Text("(\(word.romanization))")
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                }
                Text("\(word.nepali) — \(word.english)")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textPrimary)
            }

            Spacer()

            Button {
                if progress.learnedWordIDs.contains(word.id) {
                    progress.markWordForReview(word.id)
                } else {
                    progress.markWordLearned(word.id)
                }
            } label: {
                Image(systemName: progress.learnedWordIDs.contains(word.id) ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(progress.learnedWordIDs.contains(word.id) ? AppTheme.success : AppTheme.border)
            }
        }
        .appCard(padding: 12)
    }
}
