import SwiftUI

struct MockExamView: View {
    @EnvironmentObject var store: AppStore
    @State private var stage: Int = 0 // 0=intro, 1=running, 2=result
    @State private var examQuestions: [Question] = []
    @State private var currentIdx: Int = 0
    @State private var answers: [String: Int] = [:]
    @State private var remainingSec: Int = 1800
    @State private var result: MockExamResult? = nil

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            Group {
                if stage == 0 {
                    introView
                } else if stage == 1 {
                    runningView
                } else {
                    resultView
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(store.lang == .ne ? "नमुना परीक्षा" : "Mock Exam")
            .onReceive(ticker) { _ in
                guard stage == 1 else { return }
                if remainingSec > 0 {
                    remainingSec -= 1
                } else {
                    submitExam()
                }
            }
        }
    }

    private var introView: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    Image(systemName: "timer").font(.largeTitle).foregroundColor(LikhitTheme.crimson)
                    Text(store.lang == .ne ? "DOTM आधिकारिक नमुना परीक्षा" : "DOTM Official-Format Mock Exam")
                        .font(.title3.bold())
                    Text(store.track.title(store.lang) + " • " + store.track.subtitle(store.lang))
                        .font(.subheadline.bold())
                        .foregroundColor(LikhitTheme.roadNavy)
                    Divider()
                    ruleLine(store.lang == .ne ? "जम्मा प्रश्न" : "Total Questions", "25")
                    ruleLine(store.lang == .ne ? "प्रति प्रश्न अंक" : "Marks / Question", "4 (100 Total)")
                    ruleLine(store.lang == .ne ? "उत्तीर्ण अंक" : "Pass Mark", "50 / 100 (13+ Correct)")
                    ruleLine(store.lang == .ne ? "समय सीमा" : "Duration", store.lang == .ne ? "३० मिनेट" : "30 Minutes")

                    Button(action: startExam) {
                        Text(store.lang == .ne ? "परीक्षा सुरु गर्नुहोस्" : "Start Mock Exam")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(LikhitTheme.roadNavy)
                            .cornerRadius(14)
                    }
                    .padding(.top, 6)
                }
                .padding(20)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(18)

                HStack {
                    metric(store.lang == .ne ? "दिइएको" : "Taken", "\(store.mockTestsTaken)", .primary)
                    metric(store.lang == .ne ? "उत्तीर्ण" : "Passed", "\(store.mockTestsPassed)", LikhitTheme.emerald)
                    metric(store.lang == .ne ? "उत्कृष्ट" : "Best", "\(store.bestMockMarks)/100", LikhitTheme.amber)
                }
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(16)
            }
            .padding()
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
    }

    private var runningView: some View {
        let q = examQuestions[currentIdx]
        let mins = remainingSec / 60
        let secs = remainingSec % 60
        return VStack(spacing: 0) {
            HStack {
                Text("Q \(currentIdx + 1)/\(examQuestions.count) • \(answers.count)")
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                Spacer()
                Text(String(format: "%02d:%02d", mins, secs))
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(remainingSec < 300 ? LikhitTheme.crimson : LikhitTheme.emeraldBright)
                    .cornerRadius(8)
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(LikhitTheme.roadNavy)

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(q.text(store.lang))
                        .font(.headline)
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(16)

                    let opts = q.options(store.lang)
                    let labels = ["A", "B", "C", "D"]
                    ForEach(0..<opts.count, id: \.self) { optIdx in
                        let sel = answers[q.id] == optIdx
                        Button(action: { answers[q.id] = optIdx }) {
                            HStack(spacing: 12) {
                                Text(labels[optIdx])
                                    .font(.subheadline.bold())
                                    .frame(width: 30, height: 30)
                                    .background(sel ? LikhitTheme.roadNavy : Color(.tertiarySystemFill))
                                    .foregroundColor(sel ? .white : .primary)
                                    .cornerRadius(8)
                                Text(opts[optIdx]).foregroundColor(.primary).multilineTextAlignment(.leading)
                                Spacer()
                            }
                            .padding(12)
                            .background(sel ? LikhitTheme.roadNavy.opacity(0.12) : Color(.secondarySystemGroupedBackground))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(sel ? LikhitTheme.roadNavy : Color.clear, lineWidth: 2))
                            .cornerRadius(14)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }

            HStack(spacing: 12) {
                Button(action: { if currentIdx > 0 { currentIdx -= 1 } }) {
                    Text(store.lang == .ne ? "अघिल्लो" : "Prev")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                }
                .disabled(currentIdx == 0)

                if currentIdx < examQuestions.count - 1 {
                    Button(action: { currentIdx += 1 }) {
                        Text(store.lang == .ne ? "अर्को" : "Next")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(LikhitTheme.roadNavy)
                            .cornerRadius(12)
                    }
                } else {
                    Button(action: submitExam) {
                        Text(store.lang == .ne ? "बुझाउनुहोस्" : "Submit")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(LikhitTheme.emerald)
                            .cornerRadius(12)
                    }
                }
            }
            .padding()
        }
    }

    private var resultView: some View {
        let res = result!
        let wrongSet = Set(res.wrongIds)
        let wrongQs = examQuestions.filter { wrongSet.contains($0.id) }
        return ScrollView {
            VStack(spacing: 14) {
                VStack(spacing: 8) {
                    Image(systemName: res.passed ? "checkmark.seal.fill" : "xmark.octagon.fill")
                        .font(.system(size: 52))
                        .foregroundColor(res.passed ? LikhitTheme.emerald : LikhitTheme.crimson)
                    Text(res.passed ? (store.lang == .ne ? "बधाई छ! लिखित पास भयो" : "PASSED!") : (store.lang == .ne ? "असफल — पुनः प्रयास" : "NOT PASSED"))
                        .font(.title2.bold())
                        .foregroundColor(res.passed ? LikhitTheme.emerald : LikhitTheme.crimson)
                    Text("\(res.marks) / \(res.maxMarks)")
                        .font(.largeTitle.bold())
                    Button(action: { stage = 0 }) {
                        Text(store.lang == .ne ? "नयाँ नमुना परीक्षा" : "Take Another Mock Exam")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(LikhitTheme.roadNavy)
                            .cornerRadius(12)
                    }
                    .padding(.top, 8)
                }
                .padding(20)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(18)

                if !wrongQs.isEmpty {
                    ForEach(wrongQs) { wq in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(wq.text(store.lang)).font(.subheadline.bold())
                            Text((store.lang == .ne ? "सही उत्तर: " : "Correct: ") + wq.options(store.lang)[wq.correctIndex])
                                .font(.caption.bold())
                                .foregroundColor(LikhitTheme.emerald)
                            Text(wq.explanation(store.lang)).font(.caption).foregroundColor(.secondary)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(14)
                    }
                }
            }
            .padding()
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
    }

    private func startExam() {
        examQuestions = store.buildMockExam()
        answers = [:]
        currentIdx = 0
        remainingSec = 1800
        result = nil
        stage = 1
    }

    private func submitExam() {
        var correct = 0
        var wrong: [String] = []
        for q in examQuestions {
            if answers[q.id] == q.correctIndex {
                correct += 1
            } else {
                wrong.append(q.id)
            }
        }
        let marks = correct * 4
        let maxMarks = examQuestions.count * 4
        let eval = MockExamResult(totalQuestions: examQuestions.count, correctCount: correct, marks: marks, maxMarks: maxMarks, passed: marks >= 50, wrongIds: wrong)
        result = eval
        store.recordMockResult(eval)
        stage = 2
    }

    private func ruleLine(_ k: String, _ v: String) -> some View {
        HStack {
            Text(k).font(.subheadline).foregroundColor(.secondary)
            Spacer()
            Text(v).font(.subheadline.bold())
        }
    }

    private func metric(_ label: String, _ val: String, _ color: Color) -> some View {
        VStack(spacing: 4) {
            Text(val).font(.headline.bold()).foregroundColor(color)
            Text(label).font(.caption).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
