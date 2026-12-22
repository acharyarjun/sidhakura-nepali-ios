import SwiftUI

struct SavedAndInfoView: View {
    @EnvironmentObject private var store: AppStore

    private var lang: AppLanguage { store.language }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    savedChecksSection
                    offlinePrivacyCard
                    legalDisclaimerCard
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
            .background(AppTheme.pageBg.ignoresSafeArea())
            .navigationTitle(lang == .nepali ? "सुरक्षित र जानकारी" : "Saved & Info")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    LanguageToggleButton()
                }
            }
        }
    }

    private var savedChecksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(
                    lang == .nepali
                        ? "सुरक्षित करार जाँचहरू (\(store.savedChecks.count))"
                        : "Saved Contract Checks (\(store.savedChecks.count))",
                    systemImage: "bookmark.fill"
                )
                .font(.headline)
                .foregroundColor(AppTheme.navy)
                Spacer()
            }

            if store.savedChecks.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "doc.badge.plus")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text(lang == .nepali
                         ? "अहिलेसम्म कुनै करार जाँच सुरक्षित गरिएको छैन।"
                         : "No saved contract checks yet.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text(lang == .nepali
                         ? "करार जाँच ट्याबबाट आफ्नो गणना सुरक्षित गर्नुहोस्।"
                         : "Tap 'Save Contract Check' on the Check tab to store checks locally.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            } else {
                ForEach(store.savedChecks) { item in
                    savedRow(item)
                }
            }
        }
        .appCard()
    }

    private func savedRow(_ item: SavedContractCheck) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Text(item.countryFlag)
                    .font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text(lang == .nepali ? item.countryNameNe : item.countryNameEn)
                        .font(.subheadline.bold())
                        .foregroundColor(AppTheme.navy)
                    Text(item.savedAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text(item.riskLevel.label.text(lang))
                    .font(.caption2.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(AppTheme.riskColor(item.riskLevel).opacity(0.15))
                    .foregroundColor(AppTheme.riskColor(item.riskLevel))
                    .clipShape(Capsule())
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(lang == .nepali ? "अनुमानित मासिक खुद" : "Est. Monthly Net")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text(NumberFmt.npr(item.monthlyNetNPR))
                        .font(.subheadline.bold())
                        .foregroundColor(AppTheme.emerald)
                }
                Spacer()
                if item.criticalCount > 0 || item.warningCount > 0 {
                    Text(lang == .nepali
                         ? "\(item.criticalCount) गम्भीर • \(item.warningCount) चेतावनी"
                         : "\(item.criticalCount) critical • \(item.warningCount) warning")
                        .font(.caption)
                        .foregroundColor(item.criticalCount > 0 ? AppTheme.danger : AppTheme.warning)
                }
            }

            HStack(spacing: 10) {
                Button {
                    store.loadSavedCheck(item)
                } label: {
                    Label(lang == .nepali ? "लोड गर्नुहोस्" : "Open in Checker", systemImage: "arrow.up.forward.square")
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(AppTheme.emerald.opacity(0.12))
                        .foregroundColor(AppTheme.emerald)
                        .cornerRadius(8)
                }

                Spacer()

                Button(role: .destructive) {
                    if let idx = store.savedChecks.firstIndex(of: item) {
                        store.deleteSavedChecks(at: IndexSet(integer: idx))
                    }
                } label: {
                    Image(systemName: "trash")
                        .font(.caption)
                        .foregroundColor(AppTheme.danger)
                        .padding(6)
                }
            }
        }
        .padding(12)
        .background(AppTheme.pageBg)
        .cornerRadius(12)
    }

    private var offlinePrivacyCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(
                lang == .nepali ? "गोपनीयता र अफलाइन ग्यारेन्टी" : "Privacy & 100% Offline Guarantee",
                systemImage: "hand.raised.shield.fill"
            )
            .font(.headline)
            .foregroundColor(AppTheme.emerald)

            Text(lang == .nepali
                 ? "• विज्ञापन छैन, खाता (Account) आवश्यक छैन र कुनै ट्र्याकिङ छैन।\n• तपाईंको करार विवरण र स्क्यान गरिएका फोटोहरू तपाईंको फोनमै सीमित रहन्छन्।\n• इन्टरनेट बिना नै पूर्ण रूपमा चल्छ।"
                 : "• No ads, no user accounts, and no tracking.\n• All contract checks and Vision OCR scans run 100% on-device.\n• Works completely offline with zero network uploads.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard()
    }

    private var legalDisclaimerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(
                lang == .nepali ? "कानुनी अस्वीकरण (Disclaimer)" : "Important Disclaimer",
                systemImage: "info.circle.fill"
            )
            .font(.headline)
            .foregroundColor(AppTheme.navy)

            Text(lang == .nepali
                 ? "यो एप नेपाली वैदेशिक रोजगारीका श्रमिकहरूका लागि सामान्य शैक्षिक जानकारी र प्रारम्भिक सचेतनाका लागि बनाइएको हो। यो औपचारिक कानुनी परामर्श होइन। विनिमय दर र न्यूनतम तलब समयअनुसार परिवर्तन हुन सक्छन्। कुनै पनि करारमा हस्ताक्षर वा पैसा तिर्नुअघि नेपाल सरकारको वैदेशिक रोजगार विभाग (dofe.gov.np, हेल्पलाइन ११४१) वा सम्बन्धित नेपाली दूतावासबाट आधिकारिक जानकारी पुष्टि गर्नुहोस्।"
                 : "Foreign Job Contract Checker provides general educational estimates and worker-safety awareness only. It is NOT legal advice. Exchange rates, minimum wage regulations, and labor laws can change over time. Before signing any contract or paying any fee, always verify your demand letter and labor permit with Nepal's Department of Foreign Employment (dofe.gov.np, Helpline 1141) or the relevant Embassy of Nepal.")
                .font(.caption)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Divider()
            HStack {
                Text("Sidhakura.com • Foreign Job Contract Checker")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Spacer()
                Text("v1.0.0")
                    .font(.caption2.monospacedDigit())
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard()
    }
}
