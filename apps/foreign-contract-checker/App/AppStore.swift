import Foundation
import SwiftUI

enum MainTab: Int, Hashable {
    case check = 0
    case scan = 1
    case countries = 2
    case saved = 3
}

final class AppStore: ObservableObject {
    @Published var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: Self.langKey)
        }
    }
    @Published var selectedTab: MainTab = .check
    @Published var input: ContractInput = ContractInput()
    @Published var savedChecks: [SavedContractCheck] = []
    @Published var toastMessage: BilingualText? = nil

    private static let langKey = "fcc_app_language"
    private static let savedKey = "fcc_saved_checks_v1"

    init() {
        let savedLang = UserDefaults.standard.string(forKey: Self.langKey) ?? AppLanguage.english.rawValue
        self.language = AppLanguage(rawValue: savedLang) ?? .english

        if ProcessInfo.processInfo.arguments.contains("-UITesting") {
            self.language = .english
            self.input = Self.sampleRedFlagInput()
            self.savedChecks = Self.sampleSavedChecks()
        } else {
            self.loadSavedChecks()
        }
    }

    var currentAnalysis: ContractAnalysis {
        ContractAnalyzer.analyze(input)
    }

    func toggleLanguage() {
        language = (language == .english) ? .nepali : .english
    }

    func selectCountry(_ countryId: String) {
        let guide = CountryGuidesData.byId(countryId)
        input.countryId = guide.id
        input.currency = guide.currency
        input.overtimeMultiplier = guide.overtimeMultiplier
        if input.basicMonthlySalary == 0 {
            input.basicMonthlySalary = guide.minMonthlySalary
        }
    }

    func loadSampleRedFlag() {
        input = Self.sampleRedFlagInput()
        showToast(BilingualText(
            en: "Loaded sample contract with red flags",
            ne: "खतरा संकेतसहितको नमुना करार लोड गरियो"
        ))
    }

    func resetInput() {
        input = ContractInput()
        showToast(BilingualText(
            en: "Reset to fair default values",
            ne: "सामान्य पूर्वनिर्धारित मानमा रिसेट गरियो"
        ))
    }

    func saveCurrentCheck() {
        let analysis = currentAnalysis
        let criticalCount = analysis.redFlags.filter { $0.severity == .critical }.count
        let warningCount = analysis.redFlags.filter { $0.severity == .warning }.count

        let item = SavedContractCheck(
            id: UUID(),
            savedAt: Date(),
            input: input,
            countryNameEn: analysis.country.name.en,
            countryNameNe: analysis.country.name.ne,
            countryFlag: analysis.country.flag,
            monthlyNetNPR: analysis.monthlyNetNPR,
            annualNetNPR: analysis.annualNetNPR,
            riskLevel: analysis.riskLevel,
            criticalCount: criticalCount,
            warningCount: warningCount
        )
        savedChecks.insert(item, at: 0)
        persistSavedChecks()
        showToast(BilingualText(
            en: "Contract check saved offline",
            ne: "करार जाँच अफलाइन सुरक्षित गरियो"
        ))
    }

    func deleteSavedChecks(at offsets: IndexSet) {
        savedChecks.remove(atOffsets: offsets)
        persistSavedChecks()
    }

    func loadSavedCheck(_ item: SavedContractCheck) {
        input = item.input
        selectedTab = .check
        showToast(BilingualText(
            en: "Loaded saved contract check",
            ne: "सुरक्षित करार जाँच लोड गरियो"
        ))
    }

    func applyParsedOCR(_ parsed: ParsedOCRContract) {
        if let cid = parsed.detectedCountryId {
            let guide = CountryGuidesData.byId(cid)
            input.countryId = guide.id
            input.currency = guide.currency
            input.overtimeMultiplier = guide.overtimeMultiplier
        }
        if let cur = parsed.detectedCurrency {
            input.currency = cur
        }
        if let sal = parsed.detectedSalary {
            input.basicMonthlySalary = sal
        }
        if let hrs = parsed.detectedWeeklyHours {
            input.weeklyHours = hrs
        }
        if let fee = parsed.detectedRecruitmentFeeNPR {
            input.recruitmentFeeNPR = fee
        }
        if parsed.detectedPassportRetention {
            input.employerHoldsPassport = true
        }
        if parsed.detectedNoOvertime {
            input.overtimeIncluded = false
        }
        selectedTab = .check
        showToast(BilingualText(
            en: "Applied scanned values to Contract Check",
            ne: "स्क्यान गरिएका विवरण करार जाँचमा लागू गरियो"
        ))
    }

    func showToast(_ message: BilingualText) {
        withAnimation {
            toastMessage = message
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) { [weak self] in
            withAnimation {
                if self?.toastMessage == message {
                    self?.toastMessage = nil
                }
            }
        }
    }

    private func loadSavedChecks() {
        guard let data = UserDefaults.standard.data(forKey: Self.savedKey),
              let decoded = try? JSONDecoder().decode([SavedContractCheck].self, from: data) else {
            return
        }
        savedChecks = decoded
    }

    private func persistSavedChecks() {
        if let data = try? JSONEncoder().encode(savedChecks) {
            UserDefaults.standard.set(data, forKey: Self.savedKey)
        }
    }

    static func sampleRedFlagInput() -> ContractInput {
        ContractInput(
            jobTitle: "Warehouse Helper (Doha)",
            countryId: "qatar",
            currency: .qar,
            basicMonthlySalary: 900,
            weeklyHours: 60,
            overtimeIncluded: false,
            overtimeMultiplier: 1.25,
            monthlyFoodHousingDeduction: 250,
            monthlyOtherDeduction: 0,
            recruitmentFeeNPR: 145000,
            contractMonths: 24,
            employerHoldsPassport: true,
            writtenContractProvided: true,
            freeReturnTicketIncluded: false,
            medicalInsuranceIncluded: true
        )
    }

    static func sampleSavedChecks() -> [SavedContractCheck] {
        let fairInput = ContractInput(
            jobTitle: "Electrical Technician (Dubai)",
            countryId: "uae",
            currency: .aed,
            basicMonthlySalary: 1800,
            weeklyHours: 48,
            overtimeIncluded: true,
            overtimeMultiplier: 1.25,
            monthlyFoodHousingDeduction: 0,
            monthlyOtherDeduction: 0,
            recruitmentFeeNPR: 10000,
            contractMonths: 24,
            employerHoldsPassport: false,
            writtenContractProvided: true,
            freeReturnTicketIncluded: true,
            medicalInsuranceIncluded: true
        )
        let fairAnalysis = ContractAnalyzer.analyze(fairInput)

        let riskyInput = sampleRedFlagInput()
        let riskyAnalysis = ContractAnalyzer.analyze(riskyInput)

        return [
            SavedContractCheck(
                id: UUID(),
                savedAt: Date().addingTimeInterval(-3600 * 3),
                input: fairInput,
                countryNameEn: fairAnalysis.country.name.en,
                countryNameNe: fairAnalysis.country.name.ne,
                countryFlag: fairAnalysis.country.flag,
                monthlyNetNPR: fairAnalysis.monthlyNetNPR,
                annualNetNPR: fairAnalysis.annualNetNPR,
                riskLevel: fairAnalysis.riskLevel,
                criticalCount: fairAnalysis.redFlags.filter { $0.severity == .critical }.count,
                warningCount: fairAnalysis.redFlags.filter { $0.severity == .warning }.count
            ),
            SavedContractCheck(
                id: UUID(),
                savedAt: Date().addingTimeInterval(-86400 * 2),
                input: riskyInput,
                countryNameEn: riskyAnalysis.country.name.en,
                countryNameNe: riskyAnalysis.country.name.ne,
                countryFlag: riskyAnalysis.country.flag,
                monthlyNetNPR: riskyAnalysis.monthlyNetNPR,
                annualNetNPR: riskyAnalysis.annualNetNPR,
                riskLevel: riskyAnalysis.riskLevel,
                criticalCount: riskyAnalysis.redFlags.filter { $0.severity == .critical }.count,
                warningCount: riskyAnalysis.redFlags.filter { $0.severity == .warning }.count
            )
        ]
    }
}
