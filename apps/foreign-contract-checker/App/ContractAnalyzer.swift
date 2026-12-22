import Foundation

enum ContractAnalyzer {
    static func analyze(_ input: ContractInput) -> ContractAnalysis {
        let country = CountryGuidesData.byId(input.countryId)
        let rate = input.currency.nprRate

        let standardHours = max(1, country.standardWeeklyHours)
        let extraWeeklyHours = max(0, input.weeklyHours - standardHours)
        let hourlyBasic = input.basicMonthlySalary / Double(standardHours * 4)

        let estimatedOvertimeLocal: Double
        if input.overtimeIncluded && extraWeeklyHours > 0 {
            estimatedOvertimeLocal = Double(extraWeeklyHours) * 4.33 * hourlyBasic * input.overtimeMultiplier
        } else {
            estimatedOvertimeLocal = 0
        }

        let monthlyDeductionsLocal = max(0, input.monthlyFoodHousingDeduction) + max(0, input.monthlyOtherDeduction)
        let months = max(1, input.contractMonths)
        let monthlyAmortizedFeeNPR = max(0, input.recruitmentFeeNPR) / Double(months)
        let monthlyAmortizedFeeLocal = rate > 0 ? (monthlyAmortizedFeeNPR / rate) : 0

        let monthlyNetLocal = max(0, input.basicMonthlySalary + estimatedOvertimeLocal - monthlyDeductionsLocal)
        let monthlyNetNPR = monthlyNetLocal * rate
        let annualNetNPR = monthlyNetNPR * 12.0
        let totalContractNetNPR = max(0, (monthlyNetNPR * Double(months)) - max(0, input.recruitmentFeeNPR))
        let monthsToRecoverFee = monthlyNetNPR > 0 ? (max(0, input.recruitmentFeeNPR) / monthlyNetNPR) : 0

        var flags: [RedFlag] = []

        // 1. Passport retention (Critical)
        if input.employerHoldsPassport {
            flags.append(RedFlag(
                id: "passport_held",
                severity: .critical,
                title: BilingualText(
                    en: "Employer Holds Passport (Illegal)",
                    ne: "रोजगारदाताले पासपोर्ट राख्ने (गैरकानुनी)"
                ),
                detail: BilingualText(
                    en: "Keeping a worker's passport is illegal under destination labor laws and is a major indicator of forced labor. Never agree to surrender your passport.",
                    ne: "कामदारको राहदानी राख्नु गन्तव्य देशको श्रम कानूनअनुसार गैरकानुनी हो र बाध्यात्मक श्रमको गम्भीर संकेत हो। पासपोर्ट कहिल्यै नबुझाउनुहोस्।"
                )
            ))
        }

        // 2. Recruitment fee above legal / free-visa-free-ticket limit
        if country.freeVisaFreeTicketEligible && input.recruitmentFeeNPR > country.maxLegalRecruitmentFeeNPR {
            flags.append(RedFlag(
                id: "fee_over_fvft",
                severity: .critical,
                title: BilingualText(
                    en: "Fee Exceeds Free Visa / Free Ticket Limit",
                    ne: "फ्री भिसा, फ्री टिकट सीमाभन्दा बढी शुल्क"
                ),
                detail: BilingualText(
                    en: "Entered fee (NPR \(Int(input.recruitmentFeeNPR).formatted())) exceeds Nepal's NPR 10,000 service charge cap for \(country.name.en). Demand an official receipt and verify with DoFE.",
                    ne: "प्रविष्ट शुल्क (रु. \(Int(input.recruitmentFeeNPR).formatted())) \(country.name.ne) का लागि तोकिएको रु. १०,००० सेवा शुल्क सीमाभन्दा बढी छ। आधिकारिक रसिद माग्नुहोस्।"
                )
            ))
        } else if input.recruitmentFeeNPR > country.maxLegalRecruitmentFeeNPR {
            flags.append(RedFlag(
                id: "fee_high",
                severity: .warning,
                title: BilingualText(
                    en: "High Upfront Recruitment Cost",
                    ne: "उच्च अग्रिम भर्ना शुल्क"
                ),
                detail: BilingualText(
                    en: "You will need about \(String(format: "%.1f", monthsToRecoverFee)) months of full net salary just to recover NPR \(Int(input.recruitmentFeeNPR).formatted()). Verify all official fee receipts.",
                    ne: "रु. \(Int(input.recruitmentFeeNPR).formatted()) उठाउन करिब \(String(format: "%.1f", monthsToRecoverFee)) महिनाको पूरा खुद तलब लाग्छ। आधिकारिक रसिद र लागत यकिन गर्नुहोस्।"
                )
            ))
        }

        // 3. Salary below destination reference minimum
        let minInSelectedCurrency = (country.minMonthlySalary * country.currency.nprRate) / max(0.0001, rate)
        if input.basicMonthlySalary < minInSelectedCurrency * 0.98 {
            flags.append(RedFlag(
                id: "salary_below_min",
                severity: .critical,
                title: BilingualText(
                    en: "Basic Salary Below Country Minimum Reference",
                    ne: "आधारभूत तलब देशको न्यूनतम मापदण्डभन्दा कम"
                ),
                detail: BilingualText(
                    en: "Reference minimum for \(country.name.en) is \(Int(country.minMonthlySalary).formatted()) \(country.currency.rawValue)/month. Your entered basic salary is below this benchmark.",
                    ne: "\(country.name.ne) को न्यूनतम सन्दर्भ तलब \(Int(country.minMonthlySalary).formatted()) \(country.currency.rawValue)/महिना हो। तपाईंले राखेको तलब त्योभन्दा कम छ।"
                )
            ))
        }

        // 4. Excessive weekly hours (> 48h)
        if input.weeklyHours > 48 {
            let isExtreme = input.weeklyHours >= 60
            flags.append(RedFlag(
                id: "excessive_hours",
                severity: isExtreme ? .critical : .warning,
                title: BilingualText(
                    en: "Excessive Weekly Hours (\(input.weeklyHours) hrs/week)",
                    ne: "अत्यधिक साप्ताहिक कार्यसमय (\(input.weeklyHours) घण्टा/हप्ता)"
                ),
                detail: BilingualText(
                    en: "Standard legal workweek in \(country.name.en) is \(country.standardWeeklyHours) hours. Working \(input.weeklyHours) hrs/week requires clear overtime pay and a weekly rest day.",
                    ne: "\(country.name.ne) मा सामान्य कार्यसमय \(country.standardWeeklyHours) घण्टा/हप्ता हो। \(input.weeklyHours) घण्टा काम गर्दा स्पष्ट ओभरटाइम र साप्ताहिक बिदा अनिवार्य हुनुपर्छ।"
                )
            ))
        }

        // 5. Missing overtime pay
        if !input.overtimeIncluded {
            flags.append(RedFlag(
                id: "no_overtime",
                severity: input.weeklyHours > country.standardWeeklyHours ? .critical : .warning,
                title: BilingualText(
                    en: "No Overtime Pay Specified",
                    ne: "ओभरटाइम भुक्तानी उल्लेख छैन"
                ),
                detail: BilingualText(
                    en: "Labor law in \(country.name.en) requires at least \(String(format: "%.2gx", country.overtimeMultiplier)) pay for overtime hours. Do not sign a contract with unpaid overtime.",
                    ne: "\(country.name.ne) को श्रम कानूनअनुसार ओभरटाइममा कम्तीमा \(String(format: "%.2gx", country.overtimeMultiplier)) भुक्तानी पाउनुपर्छ। बिना तलब ओभरटाइम हुने करारमा हस्ताक्षर नगर्नुहोस्।"
                )
            ))
        }

        // 6. High monthly deductions (> 30% of basic salary)
        if input.basicMonthlySalary > 0 && (monthlyDeductionsLocal / input.basicMonthlySalary) > 0.30 {
            let pct = Int((monthlyDeductionsLocal / input.basicMonthlySalary) * 100)
            flags.append(RedFlag(
                id: "high_deductions",
                severity: .warning,
                title: BilingualText(
                    en: "High Monthly Deductions (\(pct)% of Basic Salary)",
                    ne: "उच्च मासिक कटौती (आधारभूत तलबको \(pct)%)"
                ),
                detail: BilingualText(
                    en: "Monthly food, housing, or other deductions take more than 30% of your basic pay. Ask for itemized deductions in writing.",
                    ne: "खाना, आवास वा अन्य कटौतीले आधारभूत तलबको ३०% भन्दा बढी हिस्सा लिइरहेको छ। लिखित विस्तृत विवरण माग्नुहोस्।"
                )
            ))
        }

        // 7. Missing written contract
        if !input.writtenContractProvided {
            flags.append(RedFlag(
                id: "no_written_contract",
                severity: .critical,
                title: BilingualText(
                    en: "No Written Contract in Understandable Language",
                    ne: "बुझिने भाषामा लिखित करारपत्र छैन"
                ),
                detail: BilingualText(
                    en: "Never travel based on verbal promises. Always keep a signed copy in Nepali or English matching your DoFE labor approval.",
                    ne: "मौखिक आश्वासनको भरमा कहिल्यै नजानुहोस्। वैदेशिक रोजगार विभागको श्रम स्वीकृतिसँग मिल्ने लिखित करारपत्र आफूसँग राख्नुहोस्।"
                )
            ))
        }

        // 8. Missing free return ticket or medical insurance
        if !input.freeReturnTicketIncluded || !input.medicalInsuranceIncluded {
            flags.append(RedFlag(
                id: "missing_benefits",
                severity: .warning,
                title: BilingualText(
                    en: "Missing Return Ticket or Medical Insurance",
                    ne: "फिर्ती टिकट वा स्वास्थ्य बीमा समावेश छैन"
                ),
                detail: BilingualText(
                    en: "Ensure both free return airfare upon contract completion and employer-paid medical/accident insurance are written into the contract.",
                    ne: "करार सकिएपछि निःशुल्क फिर्ती टिकट र रोजगारदाताले व्यहोर्ने स्वास्थ्य/दुर्घटना बीमा करारमा स्पष्ट लेखिएको हुनुपर्छ।"
                )
            ))
        }

        flags.sort { $0.severity < $1.severity }

        let criticalCount = flags.filter { $0.severity == .critical }.count
        let warningCount = flags.filter { $0.severity == .warning }.count

        let riskLevel: ContractRiskLevel
        if criticalCount > 0 {
            riskLevel = .highRisk
        } else if warningCount > 0 {
            riskLevel = .caution
        } else {
            riskLevel = .safe
        }

        return ContractAnalysis(
            country: country,
            basicSalaryLocal: input.basicMonthlySalary,
            estimatedOvertimeLocal: estimatedOvertimeLocal,
            monthlyDeductionsLocal: monthlyDeductionsLocal,
            monthlyAmortizedFeeLocal: monthlyAmortizedFeeLocal,
            monthlyNetLocal: monthlyNetLocal,
            monthlyNetNPR: monthlyNetNPR,
            annualNetNPR: annualNetNPR,
            totalContractNetNPR: totalContractNetNPR,
            monthsToRecoverFee: monthsToRecoverFee,
            redFlags: flags,
            riskLevel: riskLevel
        )
    }

    /// 100% local regex/keyword parser for OCR-extracted contract text
    static func parseOCRText(_ text: String) -> ParsedOCRContract {
        let lower = text.lowercased()
        var matchedFlags: [BilingualText] = []

        // Detect currency & salary
        var detectedCurrency: DestinationCurrency? = nil
        var detectedCountryId: String? = nil

        if lower.contains("qar") || lower.contains("qatar") || lower.contains("doha") {
            detectedCurrency = .qar; detectedCountryId = "qatar"
        } else if lower.contains("aed") || lower.contains("dubai") || lower.contains("abu dhabi") || lower.contains("uae") {
            detectedCurrency = .aed; detectedCountryId = "uae"
        } else if lower.contains("sar") || lower.contains("saudi") || lower.contains("riyadh") {
            detectedCurrency = .sar; detectedCountryId = "saudi"
        } else if lower.contains("myr") || lower.contains("rm ") || lower.contains("malaysia") {
            detectedCurrency = .myr; detectedCountryId = "malaysia"
        } else if lower.contains("kwd") || lower.contains("kuwait") {
            detectedCurrency = .kwd; detectedCountryId = "kuwait"
        } else if lower.contains("krw") || lower.contains("korea") || lower.contains("eps") {
            detectedCurrency = .krw; detectedCountryId = "south_korea"
        } else if lower.contains("jpy") || lower.contains("japan") {
            detectedCurrency = .jpy; detectedCountryId = "japan"
        } else if lower.contains("eur") || lower.contains("romania") || lower.contains("europe") {
            detectedCurrency = .eur; detectedCountryId = "romania"
        }

        let detectedSalary = firstNumber(matching: #"(?:basics*salary|monthlys*salary|salary|wage|qar|aed|sar|myr|kwd|eur|krw|jpy)[^d]{0,16}(d{2,3}(?:,d{3})+|d{2,7})"#, in: text)

        let detectedHoursInt: Int? = {
            if let hrs = firstNumber(matching: #"(d{2})s*(?:hours|hrs)s*(?:/|per)s*week"#, in: text) {
                return min(84, max(35, Int(hrs)))
            }
            if let daily = firstNumber(matching: #"(d{1,2})s*(?:hours|hrs)s*(?:/|per)s*day"#, in: text) {
                return min(84, max(35, Int(daily) * 6))
            }
            return nil
        }()

        let detectedFeeNPR = firstNumber(matching: #"(?:recruitment|agency|service|visa)s*(?:fee|charge|cost)[^d]{0,20}(?:npr|rs.?)?s*(d{2,3}(?:,d{3})+|d{4,7})"#, in: text)

        let passportRetention = lower.contains("hold passport")
            || lower.contains("retain passport")
            || lower.contains("keep passport")
            || lower.contains("passport custody")
            || lower.contains("surrender passport")
            || lower.contains("passport shall be kept")
            || lower.contains("passport will be held")

        let noOvertime = lower.contains("no overtime")
            || lower.contains("without overtime")
            || lower.contains("overtime not paid")
            || lower.contains("overtime included in basic")

        if passportRetention {
            matchedFlags.append(BilingualText(
                en: "Passport retention clause detected in text!",
                ne: "करारको पाठमा पासपोर्ट राख्ने शर्त भेटियो!"
            ))
        }
        if noOvertime {
            matchedFlags.append(BilingualText(
                en: "Clause indicates unpaid or excluded overtime.",
                ne: "ओभरटाइम भुक्तानी नहुने संकेत भेटियो।"
            ))
        }
        if let hrs = detectedHoursInt, hrs > 48 {
            matchedFlags.append(BilingualText(
                en: "Working hours (\(hrs) hrs/week) exceed 48-hour standard.",
                ne: "कार्यसमय (\(hrs) घण्टा/हप्ता) ४८ घण्टाको मानकभन्दा बढी छ।"
            ))
        }
        if let fee = detectedFeeNPR, fee > 10000 {
            matchedFlags.append(BilingualText(
                en: "Recruitment/visa fee detected: NPR \(Int(fee).formatted()).",
                ne: "भर्ना/भिसा शुल्क भेटियो: रु. \(Int(fee).formatted())।"
            ))
        }
        if lower.contains("deduct") || lower.contains("penalty") || lower.contains("forfeit") {
            matchedFlags.append(BilingualText(
                en: "Salary deduction or penalty wording found — read carefully.",
                ne: "तलब कटौती वा जरिवाना सम्बन्धी शब्द भेटियो — ध्यानपूर्वक पढ्नुहोस्।"
            ))
        }

        return ParsedOCRContract(
            rawText: text,
            detectedSalary: detectedSalary,
            detectedCurrency: detectedCurrency,
            detectedWeeklyHours: detectedHoursInt,
            detectedRecruitmentFeeNPR: detectedFeeNPR,
            detectedPassportRetention: passportRetention,
            detectedNoOvertime: noOvertime,
            detectedCountryId: detectedCountryId,
            matchedFlags: matchedFlags
        )
    }

    private static func firstNumber(matching pattern: String, in text: String) -> Double? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return nil
        }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        guard let match = regex.firstMatch(in: text, options: [], range: range),
              match.numberOfRanges > 1,
              let numRange = Range(match.range(at: 1), in: text) else {
            return nil
        }
        let cleaned = text[numRange].replacingOccurrences(of: ",", with: "")
        return Double(cleaned)
    }
}
