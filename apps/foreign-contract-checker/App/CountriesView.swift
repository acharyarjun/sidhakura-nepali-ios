import SwiftUI

struct CountriesView: View {
    @EnvironmentObject private var store: AppStore
    @State private var searchText: String = ""

    private var lang: AppLanguage { store.language }

    private var filteredCountries: [CountryGuide] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return CountryGuidesData.all }
        return CountryGuidesData.all.filter {
            $0.name.en.lowercased().contains(q)
            || $0.name.ne.contains(q)
            || $0.currency.rawValue.lowercased().contains(q)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(filteredCountries) { country in
                        NavigationLink(destination: CountryDetailView(country: country)) {
                            countryCard(country)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("country_row_\(country.id)")
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
            .background(AppTheme.pageBg.ignoresSafeArea())
            .navigationTitle(lang == .nepali ? "देशहरू र अधिकार" : "Countries")
            .navigationBarTitleDisplayMode(.large)
            .searchable(
                text: $searchText,
                prompt: lang == .nepali ? "देश खोज्नुहोस्..." : "Search destination..."
            )
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    LanguageToggleButton()
                }
            }
        }
    }

    private func countryCard(_ country: CountryGuide) -> some View {
        HStack(spacing: 14) {
            Text(country.flag)
                .font(.system(size: 38))
                .frame(width: 52, height: 52)
                .background(AppTheme.pageBg)
                .cornerRadius(12)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(country.name.text(lang))
                        .font(.headline)
                        .foregroundColor(AppTheme.navy)
                    Spacer()
                    if country.freeVisaFreeTicketEligible {
                        Text(lang == .nepali ? "फ्री भिसा/टिकट" : "Free Visa/Ticket")
                            .font(.caption2.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(AppTheme.emerald.opacity(0.14))
                            .foregroundColor(AppTheme.emerald)
                            .clipShape(Capsule())
                    }
                }

                Text(lang == .nepali
                     ? "न्यूनतम सन्दर्भ: \(Int(country.minMonthlySalary).formatted()) \(country.currency.rawValue)/महिना • \(country.standardWeeklyHours) घण्टा/हप्ता"
                     : "Min Ref: \(Int(country.minMonthlySalary).formatted()) \(country.currency.rawValue)/mo • \(country.standardWeeklyHours)h/wk")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text(country.embassyPhone)
                    .font(.caption2)
                    .foregroundColor(AppTheme.emerald)
            }

            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundColor(.secondary)
        }
        .appCard()
    }
}

struct CountryDetailView: View {
    @EnvironmentObject private var store: AppStore
    let country: CountryGuide

    private var lang: AppLanguage { store.language }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                headerCard
                infoBlock(
                    icon: "banknote.fill",
                    title: lang == .nepali ? "न्यूनतम तलब सन्दर्भ" : "Minimum Wage Reference",
                    body: country.minWageSummary.text(lang)
                )
                infoBlock(
                    icon: "airplane.departure",
                    title: lang == .nepali ? "भिसा र भर्ना शुल्क नीति" : "Free Visa / Recruitment Policy",
                    body: country.visaPolicySummary.text(lang)
                )
                infoBlock(
                    icon: "clock.badge.checkmark",
                    title: lang == .nepali ? "कार्यसमय र ओभरटाइम नियम" : "Working Hours & Overtime Rules",
                    body: country.overtimeSummary.text(lang)
                )
                checklistCard
                helplineCard

                Button {
                    store.selectCountry(country.id)
                    store.input.basicMonthlySalary = country.minMonthlySalary
                    store.selectedTab = .check
                } label: {
                    Label(
                        lang == .nepali ? "यो देशको करार जाँच गर्नुहोस्" : "Check Contract for \(country.name.en)",
                        systemImage: "checkmark.shield.fill"
                    )
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(AppTheme.emerald)
                    .foregroundColor(.white)
                    .cornerRadius(14)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(AppTheme.pageBg.ignoresSafeArea())
        .navigationTitle(country.name.text(lang))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var headerCard: some View {
        HStack(spacing: 14) {
            Text(country.flag)
                .font(.system(size: 48))
            VStack(alignment: .leading, spacing: 4) {
                Text(country.name.text(lang))
                    .font(.title3.bold())
                    .foregroundColor(.white)
                Text(lang == .nepali
                     ? "मुद्रा: \(country.currency.rawValue) (१ \(country.currency.rawValue) ≈ रु. \(String(format: "%.2f", country.currency.nprRate)))"
                     : "Currency: \(country.currency.rawValue) (1 \(country.currency.rawValue) ≈ NPR \(String(format: "%.2f", country.currency.nprRate)))")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.85))
            }
            Spacer()
        }
        .padding(18)
        .background(
            LinearGradient(colors: [AppTheme.navy, AppTheme.emerald], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(18)
    }

    private func infoBlock(icon: String, title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundColor(AppTheme.navy)
            Text(body)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard()
    }

    private var checklistCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(
                lang == .nepali ? "उड्नुअघिको सुरक्षा चेकलिस्ट" : "Pre-Departure Safety Checklist",
                systemImage: "checklist"
            )
            .font(.headline)
            .foregroundColor(AppTheme.navy)

            ForEach(Array(country.checklist.enumerated()), id: \.offset) { _, item in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(AppTheme.emerald)
                        .font(.subheadline)
                        .padding(.top, 2)
                    Text(item.text(lang))
                        .font(.subheadline)
                        .foregroundColor(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard()
    }

    private var helplineCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(
                lang == .nepali ? "आपतकालीन दूतावास र DoFE हेल्पलाइन" : "Emergency Embassy & DoFE Helpline",
                systemImage: "phone.fill"
            )
            .font(.headline)
            .foregroundColor(AppTheme.danger)

            Text(country.embassyName.text(lang))
                .font(.subheadline.bold())
                .foregroundColor(AppTheme.navy)
            Text(country.embassyPhone)
                .font(.subheadline.monospacedDigit())
                .foregroundColor(AppTheme.emerald)
            Text(country.embassyAddress)
                .font(.caption)
                .foregroundColor(.secondary)
            Divider()
            Text(country.dofeNote.text(lang))
                .font(.caption.bold())
                .foregroundColor(AppTheme.navy)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard()
    }
}
