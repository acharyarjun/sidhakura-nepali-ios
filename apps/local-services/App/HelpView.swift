import SwiftUI

struct HelpView: View {
    @EnvironmentObject var store: AppStore
    @ObservedObject private var consent = ConsentAdsManager.shared

    private var groups: [(String, String)] {
        [("emergency", store.t("🚨 आपतकालीन सेवा", "🚨 Emergency services")),
         ("utility", store.t("⚡ सार्वजनिक उपयोगिता", "⚡ Utilities")),
         ("support", store.t("🤝 सहयोग हेल्पलाइन", "🤝 Support helplines")),
         ("telecom", store.t("📱 दूरसञ्चार ग्राहक सेवा", "📱 Telecom customer care"))]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text(store.t("☎️ आपतकालीन र उपयोगिता नम्बर", "☎️ Emergency & utility numbers")).font(.title3).fontWeight(.bold)
                    Text(store.t("आधिकारिक सरकारी छोटो नम्बरहरू मात्र। प्रमाणित मिति: ", "Official government short numbers only. Verified: ") + store.helplines.verifiedOn)
                        .font(.caption).foregroundColor(.secondary)
                    ForEach(groups, id: \.0) { g in
                        let list = store.helplines.items.filter { $0.group == g.0 }
                        if !list.isEmpty {
                            Text(g.1).font(.headline).foregroundColor(LSTheme.blue).padding(.top, 6)
                            ForEach(list) { h in
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(h.name(store.lang)).font(.subheadline).fontWeight(.semibold)
                                        Text(h.desc(store.lang)).font(.caption).foregroundColor(.secondary)
                                        HStack {
                                            Text(h.number).font(.title3).fontWeight(.bold).foregroundColor(g.0 == "emergency" ? LSTheme.red : LSTheme.blue)
                                            if h.free { Pill(text: store.t("निःशुल्क", "Free"), color: LSTheme.green) }
                                        }
                                    }
                                    Spacer()
                                    Button(store.t("कल", "Call")) { ContactActions.call(h.number) }
                                        .buttonStyle(.borderedProminent)
                                        .tint(g.0 == "emergency" ? LSTheme.red : LSTheme.blue)
                                }
                                .padding(12)
                                .background(LSTheme.cardBg)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                        }
                    }
                    CardBox(title: store.t("🛟 घरभित्रको आपतकालीन सुरक्षा", "🛟 Home emergency safety"), tint: LSTheme.orange) {
                        BulletList(items: store.lang == .ne ? store.helplines.safetyTipsNe : store.helplines.safetyTipsEn)
                    }
                    CardBox(title: store.t("ℹ️ जानकारी र गोपनीयता", "ℹ️ About & privacy")) {
                        Text(store.t("Local Services Near Me सिधाकुरा मिडिया नेटवर्क प्रा.लि. को स्वतन्त्र सन्दर्भ एप हो। यो कुनै सरकारी निकायसँग आबद्ध छैन। दरहरू बजार सन्दर्भमा आधारित अनुमानित दायरा हुन्।",
                                     "Local Services Near Me is an independent reference app by Sidhakura Media Network Pvt. Ltd. It is not affiliated with any government body. Rates are indicative ranges based on market references."))
                            .font(.subheadline)
                        Text(store.t("एपमा कुनै मिस्त्रीको नम्बर पहिलेदेखि राखिएको छैन। तपाईंले सुरक्षित गर्ने सम्पर्क र कामको इतिहास यही फोनमा मात्र रहन्छ; हामीसँग कुनै सर्भर छैन। विज्ञापनका लागि Google AdMob प्रयोग हुन्छ।",
                                     "The app ships with no technician numbers. Contacts and job history you save stay only on this phone; we run no server. Ads are served by Google AdMob."))
                            .font(.subheadline)
                        HStack {
                            Button(store.lang == .ne ? "Switch to English" : "नेपालीमा बदल्नुहोस्") { store.toggleLang() }.buttonStyle(.bordered)
                            if let url = URL(string: "https://acharyarjun.github.io/local-services/privacy-policy/") {
                                Link(store.t("गोपनीयता नीति", "Privacy policy"), destination: url).buttonStyle(.bordered)
                            }
                        }
                        if consent.privacyOptionsRequired {
                            Button(store.t("विज्ञापन गोपनीयता विकल्प", "Ad privacy options")) { consent.showPrivacyOptions() }.buttonStyle(.bordered)
                        }
                        Text("© 2026 Sidhakura Media Network Pvt. Ltd. • v1.0.0").font(.caption).foregroundColor(.secondary)
                    }
                }
                .padding(14)
                .modifier(ReadableWidth())
            }
            .background(LSTheme.groupedBg)
            .navigationTitle(store.t("आपतकालीन", "Emergency"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
