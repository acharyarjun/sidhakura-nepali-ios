import Foundation

enum AppLanguage: String, CaseIterable, Codable {
    case english = "en"
    case nepali = "ne"

    var shortLabel: String {
        switch self {
        case .english: return "EN"
        case .nepali: return "नेपाली"
        }
    }

    var toggleLabel: String {
        switch self {
        case .english: return "नेपाली"
        case .nepali: return "English"
        }
    }
}

struct BilingualText: Hashable, Codable {
    let en: String
    let ne: String

    func text(_ lang: AppLanguage) -> String {
        lang == .nepali ? ne : en
    }
}

enum DestinationCurrency: String, CaseIterable, Identifiable, Codable {
    case qar = "QAR"
    case aed = "AED"
    case sar = "SAR"
    case myr = "MYR"
    case kwd = "KWD"
    case krw = "KRW"
    case jpy = "JPY"
    case eur = "EUR"

    var id: String { rawValue }

    /// Approximate NPR exchange rate (offline reference estimate)
    var nprRate: Double {
        switch self {
        case .qar: return 37.2
        case .aed: return 36.9
        case .sar: return 36.1
        case .myr: return 30.8
        case .kwd: return 440.0
        case .krw: return 0.097
        case .jpy: return 0.90
        case .eur: return 146.5
        }
    }

    var symbol: String {
        switch self {
        case .qar: return "QAR"
        case .aed: return "AED"
        case .sar: return "SAR"
        case .myr: return "MYR"
        case .kwd: return "KWD"
        case .krw: return "₩"
        case .jpy: return "¥"
        case .eur: return "€"
        }
    }
}

struct CountryGuide: Identifiable, Hashable {
    let id: String
    let flag: String
    let name: BilingualText
    let currency: DestinationCurrency
    let minMonthlySalary: Double
    let standardWeeklyHours: Int
    let overtimeMultiplier: Double
    let freeVisaFreeTicketEligible: Bool
    let maxLegalRecruitmentFeeNPR: Double
    let minWageSummary: BilingualText
    let visaPolicySummary: BilingualText
    let overtimeSummary: BilingualText
    let checklist: [BilingualText]
    let embassyName: BilingualText
    let embassyPhone: String
    let embassyAddress: String
    let dofeNote: BilingualText
}

struct ContractInput: Codable, Equatable {
    var jobTitle: String = "General Worker / Technician"
    var countryId: String = "qatar"
    var currency: DestinationCurrency = .qar
    var basicMonthlySalary: Double = 1200
    var weeklyHours: Int = 48
    var overtimeIncluded: Bool = true
    var overtimeMultiplier: Double = 1.25
    var monthlyFoodHousingDeduction: Double = 0
    var monthlyOtherDeduction: Double = 0
    var recruitmentFeeNPR: Double = 10000
    var contractMonths: Int = 24
    var employerHoldsPassport: Bool = false
    var writtenContractProvided: Bool = true
    var freeReturnTicketIncluded: Bool = true
    var medicalInsuranceIncluded: Bool = true
}

enum RedFlagSeverity: String, Codable, Comparable {
    case critical
    case warning
    case info

    static func < (lhs: RedFlagSeverity, rhs: RedFlagSeverity) -> Bool {
        let rank: (RedFlagSeverity) -> Int = {
            switch $0 {
            case .critical: return 0
            case .warning: return 1
            case .info: return 2
            }
        }
        return rank(lhs) < rank(rhs)
    }
}

struct RedFlag: Identifiable, Hashable, Codable {
    let id: String
    let severity: RedFlagSeverity
    let title: BilingualText
    let detail: BilingualText
}

enum ContractRiskLevel: String, Codable {
    case safe
    case caution
    case highRisk

    var label: BilingualText {
        switch self {
        case .safe:
            return BilingualText(en: "Looks Fair", ne: "सुरक्षित देखिन्छ")
        case .caution:
            return BilingualText(en: "Needs Caution", ne: "सावधानी आवश्यक")
        case .highRisk:
            return BilingualText(en: "High Risk", ne: "उच्च जोखिम")
        }
    }
}

struct ContractAnalysis {
    let country: CountryGuide
    let basicSalaryLocal: Double
    let estimatedOvertimeLocal: Double
    let monthlyDeductionsLocal: Double
    let monthlyAmortizedFeeLocal: Double
    let monthlyNetLocal: Double
    let monthlyNetNPR: Double
    let annualNetNPR: Double
    let totalContractNetNPR: Double
    let monthsToRecoverFee: Double
    let redFlags: [RedFlag]
    let riskLevel: ContractRiskLevel
}

struct SavedContractCheck: Identifiable, Codable, Equatable {
    let id: UUID
    let savedAt: Date
    let input: ContractInput
    let countryNameEn: String
    let countryNameNe: String
    let countryFlag: String
    let monthlyNetNPR: Double
    let annualNetNPR: Double
    let riskLevel: ContractRiskLevel
    let criticalCount: Int
    let warningCount: Int
}

struct ParsedOCRContract {
    let rawText: String
    let detectedSalary: Double?
    let detectedCurrency: DestinationCurrency?
    let detectedWeeklyHours: Int?
    let detectedRecruitmentFeeNPR: Double?
    let detectedPassportRetention: Bool
    let detectedNoOvertime: Bool
    let detectedCountryId: String?
    let matchedFlags: [BilingualText]
}
