import SwiftUI

struct TrialGuideView: View {
    @EnvironmentObject var store: AppStore
    @State private var checkedDocs: Set<String> = []

    var body: some View {
        NavigationStack {
            ScrollView {
                if let guide = store.trialGuide {
                    let stages = store.track == .ak ? guide.categoryAK : guide.categoryB
                    VStack(alignment: .leading, spacing: 14) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(store.lang == .ne ? "DOTM ७०-अंक ट्रायल र लिखित नियम" : "DOTM 70-Mark Trial & Likhit Rules")
                                .font(.headline)
                            Text(store.lang == .ne ? guide.likhitRules.summaryNe : guide.likhitRules.summaryEn)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Picker("Track", selection: $store.track) {
                                ForEach(VehicleTrack.allCases) { t in
                                    Text(t.title(store.lang)).tag(t)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                        .padding(16)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(16)

                        ForEach(stages) { st in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(store.lang == .ne ? st.titleNe : st.titleEn)
                                        .font(.subheadline.bold())
                                    Spacer()
                                    Text(store.lang == .ne ? "\(st.maxMarks) अंक" : "\(st.maxMarks) pts")
                                        .font(.caption.bold())
                                        .foregroundColor(LikhitTheme.emerald)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(LikhitTheme.emerald.opacity(0.14))
                                        .cornerRadius(8)
                                }
                                ForEach(store.lang == .ne ? st.deductionsNe : st.deductionsEn, id: \.self) { d in
                                    Text("• " + d).font(.caption)
                                }
                                Text((store.lang == .ne ? "सुझाव: " : "Pro Tip: ") + (store.lang == .ne ? st.tipNe : st.tipEn))
                                    .font(.caption)
                                    .padding(10)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(LikhitTheme.emerald.opacity(0.10))
                                    .cornerRadius(10)
                            }
                            .padding(14)
                            .background(Color(.secondarySystemGroupedBackground))
                            .cornerRadius(16)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text(store.lang == .ne ? "आवश्यक कागजात चेकलिस्ट" : "Required Documents Checklist")
                                .font(.subheadline.bold())
                            ForEach(guide.documentsChecklist) { doc in
                                let isDone = checkedDocs.contains(doc.en)
                                Button(action: {
                                    if isDone { checkedDocs.remove(doc.en) } else { checkedDocs.insert(doc.en) }
                                }) {
                                    HStack(spacing: 10) {
                                        Image(systemName: isDone ? "checkmark.square.fill" : "square")
                                            .foregroundColor(isDone ? LikhitTheme.emerald : .secondary)
                                        Text(doc.text(store.lang))
                                            .font(.caption)
                                            .foregroundColor(.primary)
                                            .multilineTextAlignment(.leading)
                                        Spacer()
                                    }
                                    .padding(.vertical, 4)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(14)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(16)

                        VStack(alignment: .leading, spacing: 8) {
                            Text(store.lang == .ne ? "आधिकारिक अस्वीकरण (Disclaimer)" : "Official Non-Affiliation Disclaimer")
                                .font(.subheadline.bold())
                            Text(
                                store.lang == .ne
                                ? "यो सिधाकुरा मिडिया नेटवर्क प्रा.लि. द्वारा प्रकाशित स्वतन्त्र अध्ययन एप हो र यातायात व्यवस्था विभाग (DOTM) वा नेपाल सरकारसँग आबद्ध छैन।"
                                : "Independent educational study app by Sidhakura Media Network Pvt. Ltd., NOT affiliated with the Department of Transport Management (DOTM) Nepal."
                            )
                            .font(.caption)
                            .foregroundColor(.secondary)
                            if let url = URL(string: "https://www.dotm.gov.np") {
                                Link("dotm.gov.np", destination: url).font(.caption.bold())
                            }
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(16)
                    }
                    .padding()
                    .frame(maxWidth: 760)
                    .frame(maxWidth: .infinity)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(store.lang == .ne ? "७०-अंक ट्रायल गाइड" : "70-Mark Trial Guide")
        }
    }
}
