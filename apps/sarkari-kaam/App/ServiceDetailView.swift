import SwiftUI

struct ServiceDetailView: View {
    @EnvironmentObject var store: AppStore
    let service: GovService

    private var shareText: String {
        let lang = store.language
        var lines: [String] = [
            service.title.get(lang),
            service.office.get(lang),
            ""
        ]
        for doc in service.documents {
            let mark = store.checkedDocs.contains(doc.id) ? "[x]" : "[ ]"
            lines.append("\(mark) \(doc.title.get(lang)) — \(doc.note.get(lang))")
        }
        if let firstPortal = service.portals.first {
            lines.append("")
            lines.append("Official: \(firstPortal.url)")
        }
        lines.append("(Sarkari Kaam Guide — Independent guide by Sidhakura)")
        return lines.joined(separator: "\n")
    }

    var body: some View {
        let lang = store.language
        let done = store.checkedCount(for: service)
        let total = service.documents.count
        let progress = store.progress(for: service)

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Overview card
                VStack(alignment: .leading, spacing: 10) {
                    Text(service.title.get(lang))
                        .font(.title2.bold())
                    Text(service.summary.get(lang))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Divider()
                    metaItem(icon: "mappin.and.ellipse", title: lang == .ne ? "कहाँ जाने (कार्यालय)" : "Where to Go", value: service.office.get(lang))
                    metaItem(icon: "banknote.fill", title: lang == .ne ? "अनुमानित सरकारी दस्तुर" : "Estimated Official Fee", value: service.fee.get(lang))
                    metaItem(icon: "clock.fill", title: lang == .ne ? "अनुमानित समय" : "Estimated Timeline", value: service.timeline.get(lang))
                }
                .padding(16)
                .background(SKTheme.cardBg)
                .cornerRadius(16)

                // Interactive Document Checklist
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(lang == .ne ? "आवश्यक कागजात चेकलिस्ट" : "Required Document Checklist")
                                .font(.headline)
                            Text(lang == .ne ? "\(done) / \(total) कागजात तयार भयो" : "\(done) of \(total) documents ready")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(done == total ? SKTheme.green : SKTheme.indigo)
                        }
                        Spacer()
                        if done > 0 {
                            Button(lang == .ne ? "रिसेट" : "Reset") {
                                store.resetChecklist(for: service)
                            }
                            .font(.caption.bold())
                        }
                    }

                    ProgressView(value: progress)
                        .tint(done == total ? SKTheme.green : SKTheme.indigo)

                    ForEach(service.documents) { doc in
                        let checked = store.checkedDocs.contains(doc.id)
                        Button {
                            store.toggleDoc(doc.id)
                        } label: {
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: checked ? "checkmark.square.fill" : "square")
                                    .foregroundColor(checked ? SKTheme.green : .secondary)
                                    .font(.title3)
                                    .padding(.top, 1)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(doc.title.get(lang))
                                        .font(.subheadline.weight(.medium))
                                        .foregroundColor(.primary)
                                        .strikethrough(checked)
                                    Text(doc.note.get(lang))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.plain)
                        Divider()
                    }
                }
                .padding(16)
                .background(SKTheme.cardBg)
                .cornerRadius(16)

                // Step-by-Step Workflow
                VStack(alignment: .leading, spacing: 12) {
                    Text(lang == .ne ? "चरणबद्ध प्रक्रिया (Step-by-Step)" : "Step-by-Step Process")
                        .font(.headline)
                    ForEach(Array(service.steps.enumerated()), id: \.offset) { idx, step in
                        HStack(alignment: .top, spacing: 12) {
                            Text("\(idx + 1)")
                                .font(.caption.bold())
                                .foregroundColor(.white)
                                .frame(width: 24, height: 24)
                                .background(SKTheme.indigo)
                                .clipShape(Circle())
                            Text(step.get(lang))
                                .font(.subheadline)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(16)
                .background(SKTheme.cardBg)
                .cornerRadius(16)

                // Common Rejection Mistakes
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(SKTheme.crimson)
                        Text(lang == .ne ? "फाइल रोकिने सामान्य गल्तीहरू (बच्नुहोस्)" : "Common Rejection Mistakes to Avoid")
                            .font(.headline)
                            .foregroundColor(SKTheme.crimson)
                    }
                    ForEach(Array(service.mistakes.enumerated()), id: \.offset) { _, m in
                        Text("• \(m.get(lang))")
                            .font(.subheadline)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(SKTheme.crimson.opacity(0.10))
                .cornerRadius(16)

                // Official .gov.np Portals
                VStack(alignment: .leading, spacing: 10) {
                    Text(lang == .ne ? "आधिकारिक सरकारी स्रोत (.gov.np)" : "Official Government Sources (.gov.np)")
                        .font(.headline)
                    ForEach(service.portals) { portal in
                        if let url = URL(string: portal.url) {
                            Link(destination: url) {
                                HStack {
                                    Image(systemName: "arrow.up.right.square")
                                    Text("\(portal.label.get(lang))")
                                        .font(.subheadline.weight(.semibold))
                                    Spacer()
                                }
                                .padding(12)
                                .background(SKTheme.indigo.opacity(0.10))
                                .cornerRadius(10)
                            }
                        }
                    }
                    Text(lang == .ne
                         ? "नोट: दस्तुर र नियम समय अनुसार परिवर्तन हुन सक्छन्। आवेदन दिनुअघि माथिको आधिकारिक .gov.np पोर्टलमा अद्यावधिक विवरण जाँच गर्नुहोस्।"
                         : "Note: Fees and procedures may change. Always verify on the official .gov.np portal above. Independent guide by Sidhakura Media Network.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(16)
                .background(SKTheme.cardBg)
                .cornerRadius(16)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(service.title.get(lang))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    store.toggleLanguage()
                } label: {
                    Text(lang == .ne ? "EN" : "नेपाली")
                        .font(.caption.bold())
                }
                Button {
                    store.toggleBookmark(service.id)
                } label: {
                    Image(systemName: store.isBookmarked(service.id) ? "bookmark.fill" : "bookmark")
                }
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
    }

    private func metaItem(icon: String, title: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(SKTheme.indigo)
                .frame(width: 20)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption.bold())
                    .foregroundColor(SKTheme.indigo)
                Text(value)
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
