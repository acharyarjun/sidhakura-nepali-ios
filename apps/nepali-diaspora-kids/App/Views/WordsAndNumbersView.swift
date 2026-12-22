import SwiftUI

enum WordsSection: String, CaseIterable, Identifiable {
    case words = "शब्द (Words)"
    case numbers = "संख्या (१–२०)"

    var id: String { rawValue }
}

struct WordsAndNumbersView: View {
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var speech: SpeechService
    @Binding var selectedSection: WordsSection

    @State private var selectedCategory: WordCategory = .family
    @State private var highlightedId: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Picker("Section", selection: $selectedSection) {
                    ForEach(WordsSection.allCases) { sec in
                        Text(sec.rawValue).tag(sec)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 18)
                .padding(.top, 8)

                if selectedSection == .words {
                    categoryPills
                    wordsGrid
                } else {
                    numbersGrid
                }
            }
            .background(AppTheme.creamBackground.ignoresSafeArea())
            .navigationTitle("शब्द र संख्या • Words & Numbers")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var categoryPills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(WordCategory.allCases) { category in
                    let isSelected = category == selectedCategory
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedCategory = category
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Text(category.emoji)
                            Text("\(category.rawValue) • \(category.nepaliTitle)")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(isSelected ? .white : AppTheme.inkDark)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(isSelected ? category.accentColor : Color.white)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(category.accentColor.opacity(isSelected ? 0 : 0.35), lineWidth: 1.5)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 2)
        }
    }

    private var wordsGrid: some View {
        let items = NepaliData.words(for: selectedCategory)
        return ScrollView {
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 155, maximum: 220), spacing: 14)],
                spacing: 14
            ) {
                ForEach(items) { word in
                    let isPracticed = progress.practicedWords.contains(word.id)
                    let isPopping = highlightedId == word.id

                    Button {
                        speech.speak(nepali: word.nepali, romanized: word.romanized)
                        progress.markWordPracticed(word.id)
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.55)) {
                            highlightedId = word.id
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                            if highlightedId == word.id {
                                highlightedId = nil
                            }
                        }
                    } label: {
                        VStack(spacing: 8) {
                            HStack {
                                if isPracticed {
                                    Image(systemName: "star.fill")
                                        .font(.system(size: 13))
                                        .foregroundColor(AppTheme.marigold)
                                }
                                Spacer()
                                Image(systemName: "speaker.wave.2.fill")
                                    .font(.system(size: 15))
                                    .foregroundColor(word.category.accentColor)
                            }

                            Text(word.emoji)
                                .font(.system(size: 52))
                                .scaleEffect(isPopping ? 1.15 : 1.0)

                            Text(word.nepali)
                                .font(.system(size: 24, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.inkDark)

                            Text(word.romanized)
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(word.category.accentColor)

                            Text(word.english)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(AppTheme.inkMuted)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, minHeight: 174)
                        .kidCard(borderColor: word.category.accentColor.opacity(0.32))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
            .frame(maxWidth: 880)
            .frame(maxWidth: .infinity)
        }
    }

    private var numbersGrid: some View {
        ScrollView {
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 155, maximum: 220), spacing: 14)],
                spacing: 14
            ) {
                ForEach(Array(NepaliData.numbers.enumerated()), id: \.element.id) { idx, item in
                    let color = AppTheme.color(at: idx)
                    Button {
                        speech.speak(nepali: item.nepaliWord, romanized: item.romanized)
                        progress.awardStars(0)
                    } label: {
                        VStack(spacing: 6) {
                            HStack {
                                Text("\(item.value)")
                                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 3)
                                    .background(color)
                                    .clipShape(Capsule())
                                Spacer()
                                Text(item.emoji)
                                    .font(.system(size: 20))
                            }

                            Text(item.devanagari)
                                .font(.system(size: 48, weight: .heavy, design: .rounded))
                                .foregroundColor(color)

                            Text(item.nepaliWord)
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(AppTheme.inkDark)

                            Text("\(item.romanized) • \(item.english)")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(AppTheme.inkMuted)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, minHeight: 156)
                        .kidCard(borderColor: color.opacity(0.32))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
            .frame(maxWidth: 880)
            .frame(maxWidth: .infinity)
        }
    }
}
