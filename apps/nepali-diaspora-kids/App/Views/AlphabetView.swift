import SwiftUI

struct AlphabetView: View {
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var speech: SpeechService
    @Binding var selectedGroup: LetterGroup
    @State private var activeLetter: NepaliLetter?

    private var letters: [NepaliLetter] {
        selectedGroup == .vowels ? NepaliData.vowels : NepaliData.consonants
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Picker("Letter Group", selection: $selectedGroup) {
                    ForEach(LetterGroup.allCases) { group in
                        Text(group.rawValue).tag(group)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 18)
                .padding(.top, 8)

                ScrollView {
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 102, maximum: 140), spacing: 14)],
                        spacing: 14
                    ) {
                        ForEach(Array(letters.enumerated()), id: \.element.id) { index, letter in
                            letterTile(letter: letter, index: index)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .frame(maxWidth: 880)
                    .frame(maxWidth: .infinity)
                }
            }
            .background(AppTheme.creamBackground.ignoresSafeArea())
            .navigationTitle("वर्णमाला • Alphabet")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $activeLetter) { letter in
                LetterDetailSheet(letter: letter)
                    .environmentObject(progress)
                    .environmentObject(speech)
            }
        }
    }

    private func letterTile(letter: NepaliLetter, index: Int) -> some View {
        let color = AppTheme.color(at: index)
        let isDone = progress.practicedLetters.contains(letter.symbol)

        return Button {
            speech.speak(nepali: letter.symbol, romanized: letter.romanized)
            activeLetter = letter
        } label: {
            VStack(spacing: 4) {
                HStack {
                    Text(letter.emoji)
                        .font(.system(size: 16))
                    Spacer()
                    if isDone {
                        Image(systemName: "star.fill")
                            .font(.system(size: 13))
                            .foregroundColor(AppTheme.marigold)
                    }
                }

                Text(letter.symbol)
                    .font(.system(size: 46, weight: .heavy, design: .rounded))
                    .foregroundColor(color)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)

                Text(letter.romanized)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.inkDark)

                Text(letter.exampleWord)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.inkMuted)
                    .lineLimit(1)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 124)
            .kidCard(borderColor: color.opacity(0.32), cornerRadius: 20)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("letter_tile_\(letter.id)")
    }
}

struct TraceStroke: Identifiable {
    let id = UUID()
    var points: [CGPoint]
    var color: Color
}

struct LetterDetailSheet: View {
    let letter: NepaliLetter
    @EnvironmentObject private var progress: ProgressStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.dismiss) private var dismiss

    @State private var strokes: [TraceStroke] = []
    @State private var activeStroke: [CGPoint] = []
    @State private var selectedInk: Color = AppTheme.saffron
    @State private var tracedCelebration = false

    private let inkColors: [Color] = [
        AppTheme.saffron,
        AppTheme.skyBlue,
        AppTheme.emerald,
        AppTheme.crimson,
        AppTheme.berry
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    // Header Card
                    VStack(spacing: 10) {
                        HStack(spacing: 18) {
                            Text(letter.symbol)
                                .font(.system(size: 76, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.saffron)
                                .frame(width: 108, height: 108)
                                .background(AppTheme.saffron.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Sound: \(letter.romanized)")
                                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                                    .foregroundColor(AppTheme.inkDark)

                                HStack(spacing: 6) {
                                    Text(letter.emoji)
                                        .font(.system(size: 26))
                                    Text(letter.exampleWord)
                                        .font(.system(size: 22, weight: .bold, design: .rounded))
                                        .foregroundColor(AppTheme.crimson)
                                }

                                Text("\(letter.exampleRomanized) — \(letter.exampleEnglish)")
                                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                                    .foregroundColor(AppTheme.inkMuted)
                            }
                            Spacer()
                        }

                        HStack(spacing: 12) {
                            Button {
                                speech.speak(nepali: letter.symbol, romanized: letter.romanized)
                            } label: {
                                Label("Hear Letter", systemImage: "speaker.wave.2.fill")
                                    .font(.system(size: 15, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(AppTheme.skyBlue)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }

                            Button {
                                speech.speak(nepali: letter.exampleWord, romanized: letter.exampleRomanized)
                            } label: {
                                Label("Hear Word", systemImage: "music.note")
                                    .font(.system(size: 15, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(AppTheme.emerald)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                        }
                    }
                    .padding(16)
                    .kidCard(borderColor: AppTheme.saffron.opacity(0.3))

                    // Tracing Pad
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Finger Trace • औँलाले लेखौँ")
                                .font(.system(size: 18, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.inkDark)
                            Spacer()
                            Button("Clear") {
                                strokes.removeAll()
                                activeStroke.removeAll()
                            }
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.crimson)
                        }

                        ZStack {
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .fill(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                                        .stroke(selectedInk.opacity(0.35), style: StrokeStyle(lineWidth: 2.5, dash: [8, 6]))
                                )

                            Text(letter.symbol)
                                .font(.system(size: 175, weight: .bold, design: .rounded))
                                .foregroundColor(Color.gray.opacity(0.16))
                                .allowsHitTesting(false)

                            Canvas { context, _ in
                                for stroke in strokes {
                                    draw(points: stroke.points, color: stroke.color, in: &context)
                                }
                                if !activeStroke.isEmpty {
                                    draw(points: activeStroke, color: selectedInk, in: &context)
                                }
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { value in
                                        activeStroke.append(value.location)
                                    }
                                    .onEnded { _ in
                                        if !activeStroke.isEmpty {
                                            strokes.append(TraceStroke(points: activeStroke, color: selectedInk))
                                            activeStroke = []
                                        }
                                    }
                            )
                        }
                        .frame(height: 250)

                        HStack(spacing: 12) {
                            ForEach(Array(inkColors.enumerated()), id: \.offset) { _, color in
                                Button {
                                    selectedInk = color
                                } label: {
                                    Circle()
                                        .fill(color)
                                        .frame(width: 32, height: 32)
                                        .overlay(
                                            Circle()
                                                .stroke(Color.white, lineWidth: selectedInk == color ? 3 : 0)
                                                .padding(2)
                                        )
                                        .shadow(color: color.opacity(0.35), radius: 3, x: 0, y: 2)
                                }
                            }

                            Spacer()

                            Button {
                                progress.markLetterPracticed(letter.symbol, awardStar: true)
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                                    tracedCelebration = true
                                }
                            } label: {
                                Label(tracedCelebration ? "Great Job! ⭐" : "I Traced It!", systemImage: "star.fill")
                                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(tracedCelebration ? AppTheme.emerald : AppTheme.saffron)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(16)
                    .kidCard(borderColor: AppTheme.skyBlue.opacity(0.28))
                }
                .padding(18)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .background(AppTheme.creamBackground.ignoresSafeArea())
            .navigationTitle("Practice \(letter.symbol)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .accessibilityIdentifier("close_letter_sheet")
                }
            }
        }
    }

    private func draw(points: [CGPoint], color: Color, in context: inout GraphicsContext) {
        guard let first = points.first else { return }
        var path = Path()
        path.move(to: first)
        for pt in points.dropFirst() {
            path.addLine(to: pt)
        }
        context.stroke(
            path,
            with: .color(color),
            style: StrokeStyle(lineWidth: 12, lineCap: .round, lineJoin: .round)
        )
    }
}
