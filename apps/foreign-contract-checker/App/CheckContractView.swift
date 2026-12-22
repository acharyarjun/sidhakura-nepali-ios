import SwiftUI

struct CheckContractView: View {
    @EnvironmentObject private var store: AppStore

    private var lang: AppLanguage { store.language }
    private var analysis: ContractAnalysis { store.currentAnalysis }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    summaryHeroCard
                    redFlagsSection
                    destinationAndSalaryCard
                    deductionsAndDurationCard
                    protectionsCard
                    actionButtonsRow
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
            .background(AppTheme.pageBg.ignoresSafeArea())
            .navigationTitle(lang == .nepali ? "करार जाँच" : "Check Contract")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    LanguageToggleButton()
                }
            }
        }
    }

    private var summaryHeroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                HStack(spacing: 8) {
                    Text(analysis.country.flag)
                        .font(.title2)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(analysis.country.name.text(lang))
                            .font(.headline)
                            .foregroundColor(.white)
                        Text(lang == .nepali ? "अनुमानित खुद तलब (अफलाइन)" : "Estimated Net Take-Home (Offline)")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.75))
                    }
                }
                Spacer()
                riskBadge
            }

            Divider().background(Color.white.opacity(0.2))

            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(lang == .nepali ? "मासिक खुद (अनुमानित)" : "Monthly Net (Est.)")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.75))
                    Text(NumberFmt.npr(analysis.monthlyNetNPR))
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    Text(NumberFmt.local(analysis.monthlyNetLocal, currency: store.input.currency))
                        .font(.caption.monospacedDigit())
                        .foregroundColor(AppTheme.emeraldBright)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(lang == .nepali ? "वार्षिक खुद (अनुमानित)" : "Annual Net (Est.)")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.75))
                    Text(NumberFmt.npr(analysis.annualNetNPR))
                        .font(.title3.bold())
                        .foregroundColor(.white)
                    if analysis.monthsToRecoverFee > 0 {
                        Text(lang == .nepali
                             ? "लागत उठ्न: \(String(format: "%.1f", analysis.monthsToRecoverFee)) महिना"
                             : "Fee payback: \(String(format: "%.1f", analysis.monthsToRecoverFee)) mos")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
            }
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [AppTheme.navy, AppTheme.navySurface, AppTheme.emerald.opacity(0.9)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .shadow(color: AppTheme.navy.opacity(0.18), radius: 10, x: 0, y: 4)
    }

    private var riskBadge: some View {
        let color = AppTheme.riskColor(analysis.riskLevel)
        let icon: String = {
            switch analysis.riskLevel {
            case .safe: return "checkmark.shield.fill"
            case .caution: return "exclamationmark.triangle.fill"
            case .highRisk: return "xmark.octagon.fill"
            }
        }()
        return HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.caption.bold())
            Text(analysis.riskLevel.label.text(lang))
                .font(.caption.bold())
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color)
        .foregroundColor(.white)
        .clipShape(Capsule())
    }

    private var redFlagsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(
                    lang == .nepali
                        ? "खतरा संकेत र चेतावनी (\(analysis.redFlags.count))"
                        : "Red Flags & Advisories (\(analysis.redFlags.count))",
                    systemImage: analysis.redFlags.isEmpty ? "checkmark.seal.fill" : "exclamationmark.shield.fill"
                )
                .font(.headline)
                .foregroundColor(analysis.redFlags.isEmpty ? AppTheme.safe : AppTheme.navy)
                Spacer()
            }

            if analysis.redFlags.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(AppTheme.safe)
                    Text(lang == .nepali
                         ? "मुख्य खतरा संकेत भेटिएनन्। तैपनि हस्ताक्षर गर्नुअघि DoFE श्रम स्वीकृति र लिखित करार यकिन गर्नुहोस्।"
                         : "No major red flags detected. Still verify your DoFE labor permit and written contract before signing.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 4)
            } else {
                ForEach(analysis.redFlags) { flag in
                    let accent = AppTheme.severityColor(flag.severity)
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: flag.severity == .critical ? "exclamationmark.octagon.fill" : "exclamationmark.triangle.fill")
                            .foregroundColor(accent)
                            .font(.body)
                            .padding(.top, 2)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(flag.title.text(lang))
                                .font(.subheadline.bold())
                                .foregroundColor(accent)
                            Text(flag.detail.text(lang))
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(12)
                    .background(accent.opacity(0.08))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(accent.opacity(0.25), lineWidth: 1)
                    )
                }
            }
        }
        .appCard()
    }

    private var destinationAndSalaryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(lang == .nepali ? "१. गन्तव्य देश र तलब" : "1. Destination & Salary")
                .font(.headline)
                .foregroundColor(AppTheme.navy)

            HStack {
                Text(lang == .nepali ? "गन्तव्य देश" : "Destination Country")
                    .font(.subheadline)
                Spacer()
                Picker("", selection: Binding(
                    get: { store.input.countryId },
                    set: { store.selectCountry($0) }
                )) {
                    ForEach(CountryGuidesData.all) { country in
                        Text("\(country.flag) \(country.name.text(lang))").tag(country.id)
                    }
                }
                .pickerStyle(.menu)
                .tint(AppTheme.emerald)
            }

            Divider()

            HStack {
                Text(lang == .nepali ? "मुद्रा" : "Currency")
                    .font(.subheadline)
                Spacer()
                Picker("", selection: $store.input.currency) {
                    ForEach(DestinationCurrency.allCases) { cur in
                        Text("\(cur.rawValue) (≈ रु.\(String(format: "%.1f", cur.nprRate)))").tag(cur)
                    }
                }
                .pickerStyle(.menu)
                .tint(AppTheme.emerald)
            }

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                Text(lang == .nepali
                     ? "मासिक आधारभूत तलब (\(store.input.currency.rawValue))"
                     : "Basic Monthly Salary (\(store.input.currency.rawValue))")
                    .font(.subheadline)
                TextField("1200", value: $store.input.basicMonthlySalary, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(lang == .nepali ? "साप्ताहिक कार्यसमय" : "Weekly Working Hours")
                        .font(.subheadline)
                    Spacer()
                    Text("\(store.input.weeklyHours) \(lang == .nepali ? "घण्टा/हप्ता" : "hrs/week")")
                        .font(.subheadline.bold())
                        .foregroundColor(store.input.weeklyHours > 48 ? AppTheme.danger : AppTheme.emerald)
                }
                Slider(
                    value: Binding(
                        get: { Double(store.input.weeklyHours) },
                        set: { store.input.weeklyHours = Int($0.rounded()) }
                    ),
                    in: 35...84,
                    step: 1
                )
                .tint(store.input.weeklyHours > 48 ? AppTheme.danger : AppTheme.emerald)
            }

            Toggle(isOn: $store.input.overtimeIncluded) {
                Text(lang == .nepali ? "ओभरटाइम भुक्तानी समावेश छ" : "Overtime Pay Included")
                    .font(.subheadline)
            }
            .tint(AppTheme.emerald)

            if store.input.overtimeIncluded {
                HStack {
                    Text(lang == .nepali ? "ओभरटाइम दर" : "Overtime Rate")
                        .font(.subheadline)
                    Spacer()
                    Picker("", selection: $store.input.overtimeMultiplier) {
                        Text("1.25x").tag(1.25)
                        Text("1.5x").tag(1.5)
                        Text("1.75x").tag(1.75)
                        Text("2.0x").tag(2.0)
                    }
                    .pickerStyle(.segmented)
                    .frame(maxWidth: 230)
                }
            }
        }
        .appCard()
    }

    private var deductionsAndDurationCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(lang == .nepali ? "२. कटौती, शुल्क र करार अवधि" : "2. Deductions, Fees & Duration")
                .font(.headline)
                .foregroundColor(AppTheme.navy)

            VStack(alignment: .leading, spacing: 6) {
                Text(lang == .nepali
                     ? "मासिक खाना/आवास कटौती (\(store.input.currency.rawValue))"
                     : "Monthly Food / Housing Deduction (\(store.input.currency.rawValue))")
                    .font(.subheadline)
                TextField("0", value: $store.input.monthlyFoodHousingDeduction, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(lang == .nepali
                     ? "भर्ना / भिसा / टिकट शुल्क (एकपटक, रु. NPR)"
                     : "Recruitment / Visa / Ticket Fee (One-Time, NPR)")
                    .font(.subheadline)
                TextField("10000", value: $store.input.recruitmentFeeNPR, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
            }

            HStack {
                Text(lang == .nepali ? "करार अवधि" : "Contract Duration")
                    .font(.subheadline)
                Spacer()
                Picker("", selection: $store.input.contractMonths) {
                    Text(lang == .nepali ? "१२ महिना" : "12 mos").tag(12)
                    Text(lang == .nepali ? "२४ महिना" : "24 mos").tag(24)
                    Text(lang == .nepali ? "३६ महिना" : "36 mos").tag(36)
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 230)
            }
        }
        .appCard()
    }

    private var protectionsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(lang == .nepali ? "३. कामदार सुरक्षा शर्तहरू" : "3. Worker Protection Clauses")
                .font(.headline)
                .foregroundColor(AppTheme.navy)

            Toggle(isOn: $store.input.employerHoldsPassport) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(lang == .nepali ? "रोजगारदाताले पासपोर्ट राख्ने शर्त छ?" : "Employer Holds Passport?")
                        .font(.subheadline.bold())
                        .foregroundColor(store.input.employerHoldsPassport ? AppTheme.danger : .primary)
                    Text(lang == .nepali ? "पासपोर्ट जफत गर्नु गैरकानुनी हो" : "Keeping a worker's passport is illegal")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .tint(AppTheme.danger)

            Divider()

            Toggle(isOn: $store.input.writtenContractProvided) {
                Text(lang == .nepali ? "नेपाली/अंग्रेजी लिखित करारपत्र दिइन्छ" : "Written Contract in Nepali/English Provided")
                    .font(.subheadline)
            }
            .tint(AppTheme.emerald)

            Toggle(isOn: $store.input.freeReturnTicketIncluded) {
                Text(lang == .nepali ? "निःशुल्क फिर्ती टिकट समावेश छ" : "Free Return Air Ticket Included")
                    .font(.subheadline)
            }
            .tint(AppTheme.emerald)

            Toggle(isOn: $store.input.medicalInsuranceIncluded) {
                Text(lang == .nepali ? "स्वास्थ्य र दुर्घटना बीमा समावेश छ" : "Medical & Accident Insurance Included")
                    .font(.subheadline)
            }
            .tint(AppTheme.emerald)
        }
        .appCard()
    }

    private var actionButtonsRow: some View {
        VStack(spacing: 10) {
            Button {
                store.saveCurrentCheck()
            } label: {
                Label(
                    lang == .nepali ? "यो करार जाँच सुरक्षित गर्नुहोस्" : "Save Contract Check",
                    systemImage: "bookmark.fill"
                )
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(AppTheme.emerald)
                .foregroundColor(.white)
                .cornerRadius(14)
            }
            .accessibilityIdentifier("save_check_button")

            HStack(spacing: 10) {
                Button {
                    store.loadSampleRedFlag()
                } label: {
                    Label(
                        lang == .nepali ? "नमुना खतरा करार" : "Sample Red-Flag",
                        systemImage: "exclamationmark.triangle"
                    )
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(AppTheme.warning.opacity(0.12))
                    .foregroundColor(AppTheme.warning)
                    .cornerRadius(12)
                }

                Button {
                    store.resetInput()
                } label: {
                    Label(
                        lang == .nepali ? "रिसेट" : "Reset",
                        systemImage: "arrow.counterclockwise"
                    )
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(AppTheme.navy.opacity(0.08))
                    .foregroundColor(AppTheme.navy)
                    .cornerRadius(12)
                }
            }
        }
    }
}
