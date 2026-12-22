import SwiftUI

struct SignsView: View {
    @EnvironmentObject var store: AppStore
    @State private var category: String = "all"
    @State private var selectedSign: TrafficSign? = nil
    @State private var quizMode: Bool = false
    @State private var quizTarget: TrafficSign? = nil
    @State private var quizOptions: [TrafficSign] = []
    @State private var quizPicked: String? = nil
    @State private var quizScore: Int = 0
    @State private var quizRounds: Int = 0

    private var filtered: [TrafficSign] {
        if category == "all" { return store.signs }
        return store.signs.filter { $0.category == category }
    }

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 12)]

    var body: some View {
        NavigationStack {
            Group {
                if quizMode, let target = quizTarget {
                    signQuizView(target: target)
                } else {
                    galleryView
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(store.lang == .ne ? "ट्राफिक चिन्ह" : "Traffic Signs")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        if quizMode {
                            quizMode = false
                        } else {
                            startQuizRound()
                            quizMode = true
                        }
                    }) {
                        Text(quizMode ? (store.lang == .ne ? "ग्यालरी" : "Gallery") : (store.lang == .ne ? "साइन क्विज" : "Sign Quiz"))
                            .font(.subheadline.bold())
                    }
                }
            }
            .sheet(item: $selectedSign) { s in
                VStack(spacing: 16) {
                    TrafficSignBadgeView(sign: s, size: 120)
                    Text(s.name(store.lang)).font(.title3.bold()).multilineTextAlignment(.center)
                    Text(s.desc(store.lang)).font(.body).multilineTextAlignment(.center).foregroundColor(.secondary)
                    Text(store.lang == .ne ? s.nameEn : s.nameNe).font(.caption).foregroundColor(.secondary)
                    Button(store.lang == .ne ? "बन्द गर्नुहोस्" : "Close") { selectedSign = nil }
                        .buttonStyle(.borderedProminent)
                }
                .padding(24)
                .presentationDetents([.medium])
            }
        }
    }

    private var galleryView: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    catChip("all", store.lang == .ne ? "सबै (\(store.signs.count))" : "All (\(store.signs.count))")
                    catChip("regulatory", store.lang == .ne ? "आदेशात्मक" : "Regulatory")
                    catChip("warning", store.lang == .ne ? "सचेतक" : "Warning")
                    catChip("informative", store.lang == .ne ? "सूचनामूलक" : "Informative")
                }
                .padding(.horizontal)
                .padding(.vertical, 10)
            }

            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(filtered) { sign in
                        Button(action: { selectedSign = sign }) {
                            VStack(spacing: 8) {
                                TrafficSignBadgeView(sign: sign, size: 76)
                                Text(sign.name(store.lang))
                                    .font(.caption.bold())
                                    .foregroundColor(.primary)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .cornerRadius(16)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
        }
    }

    private func signQuizView(target: TrafficSign) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                Text(store.lang == .ne ? "स्कोर: \(quizScore) / \(quizRounds)" : "Score: \(quizScore) / \(quizRounds)")
                    .font(.subheadline.bold())
                    .foregroundColor(LikhitTheme.roadNavy)

                VStack(spacing: 12) {
                    TrafficSignBadgeView(sign: target, size: 128)
                    Text(store.lang == .ne ? "यो ट्राफिक चिन्हको अर्थ के हो?" : "What does this traffic sign mean?")
                        .font(.headline)
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(18)

                ForEach(quizOptions) { opt in
                    let revealed = quizPicked != nil
                    let correct = opt.id == target.id
                    let selected = quizPicked == opt.id
                    Button(action: {
                        guard quizPicked == nil else { return }
                        quizPicked = opt.id
                        quizRounds += 1
                        if correct { quizScore += 1 }
                    }) {
                        Text(opt.name(store.lang))
                            .font(.subheadline.bold())
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(
                                revealed && correct ? LikhitTheme.emerald.opacity(0.16)
                                : (revealed && selected ? LikhitTheme.crimson.opacity(0.16) : Color(.secondarySystemGroupedBackground))
                            )
                            .cornerRadius(14)
                    }
                    .buttonStyle(.plain)
                }

                if quizPicked != nil {
                    Button(action: startQuizRound) {
                        Text(store.lang == .ne ? "अर्को चिन्ह" : "Next Sign")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(LikhitTheme.roadNavy)
                            .cornerRadius(12)
                    }
                }
            }
            .padding()
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
    }

    private func startQuizRound() {
        let shuffled = store.signs.shuffled()
        guard let first = shuffled.first else { return }
        quizTarget = first
        quizOptions = Array(shuffled.prefix(4)).shuffled()
        quizPicked = nil
    }

    private func catChip(_ key: String, _ title: String) -> some View {
        let active = category == key
        return Button(action: { category = key }) {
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
}
