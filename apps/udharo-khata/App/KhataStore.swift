import Foundation
import SwiftUI

final class KhataStore: ObservableObject {
    @Published var language: AppLanguage = .nepali {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: "khata_lang") }
    }
    @Published var shopProfile: ShopProfile = ShopProfile()
    @Published var customers: [Customer] = []
    @Published var transactions: [LedgerTransaction] = []

    var strings: AppStrings { AppStrings.forLanguage(language) }

    private let storageURL: URL = {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent("udharo_khata_v1.json")
    }()

    init() {
        if let savedLang = UserDefaults.standard.string(forKey: "khata_lang"),
           let parsed = AppLanguage(rawValue: savedLang) {
            language = parsed
        }
        let args = ProcessInfo.processInfo.arguments
        if args.contains("--uitesting") || args.contains("--sample-data") {
            loadSampleKiranaData(persist: false)
        } else {
            loadFromDisk()
        }
    }

    func toggleLanguage() {
        language = (language == .nepali) ? .english : .nepali
    }

    // MARK: - Computed Summaries

    var customerSummaries: [CustomerSummary] {
        let grouped = Dictionary(grouping: transactions, by: { $0.customerId })
        return customers.map { c in
            let txs = grouped[c.id] ?? []
            let bal = txs.reduce(Int64(0)) { acc, tx in
                acc + (tx.type == .gaveCredit ? tx.amountPaisa : -tx.amountPaisa)
            }
            let last = txs.map { $0.timestamp }.max()
            return CustomerSummary(
                customer: c,
                balancePaisa: bal,
                lastActivity: last,
                transactionCount: txs.count
            )
        }.sorted { lhs, rhs in
            (lhs.lastActivity ?? lhs.customer.createdAt) > (rhs.lastActivity ?? rhs.customer.createdAt)
        }
    }

    var totalToReceivePaisa: Int64 {
        customerSummaries.filter { $0.balancePaisa > 0 }.reduce(0) { $0 + $1.balancePaisa }
    }

    var totalToGivePaisa: Int64 {
        customerSummaries.filter { $0.balancePaisa < 0 }.reduce(0) { $0 + abs($1.balancePaisa) }
    }

    var netBalancePaisa: Int64 {
        totalToReceivePaisa - totalToGivePaisa
    }

    func entriesWithRunningBalance(for customerId: UUID) -> [TransactionWithRunningBalance] {
        let chronological = transactions
            .filter { $0.customerId == customerId }
            .sorted { $0.timestamp < $1.timestamp }
        var running: Int64 = 0
        let computed = chronological.map { tx -> TransactionWithRunningBalance in
            running += (tx.type == .gaveCredit ? tx.amountPaisa : -tx.amountPaisa)
            return TransactionWithRunningBalance(transaction: tx, runningBalancePaisa: running)
        }
        return computed.reversed()
    }

    func todayTotals() -> (credit: Int64, received: Int64) {
        let start = Calendar.current.startOfDay(for: Date())
        return totals(since: start)
    }

    func monthTotals() -> (credit: Int64, received: Int64) {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month], from: Date())
        let start = cal.date(from: comps) ?? Date()
        return totals(since: start)
    }

    private func totals(since startDate: Date) -> (credit: Int64, received: Int64) {
        var credit: Int64 = 0
        var received: Int64 = 0
        for tx in transactions where tx.timestamp >= startDate {
            if tx.type == .gaveCredit { credit += tx.amountPaisa }
            else { received += tx.amountPaisa }
        }
        return (credit, received)
    }

    // MARK: - Mutations

    func addCustomer(name: String, phone: String, address: String, note: String, creditLimitPaisa: Int64?) {
        let c = Customer(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            phone: phone.trimmingCharacters(in: .whitespacesAndNewlines),
            address: address.trimmingCharacters(in: .whitespacesAndNewlines),
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            creditLimitPaisa: creditLimitPaisa
        )
        customers.append(c)
        saveToDisk()
    }

    func updateCustomer(_ updated: Customer) {
        if let idx = customers.firstIndex(where: { $0.id == updated.id }) {
            customers[idx] = updated
            saveToDisk()
        }
    }

    func deleteCustomer(_ customer: Customer) {
        customers.removeAll { $0.id == customer.id }
        transactions.removeAll { $0.customerId == customer.id }
        saveToDisk()
    }

    func addTransaction(customerId: UUID, type: TxType, amountPaisa: Int64, itemDescription: String) {
        let tx = LedgerTransaction(
            customerId: customerId,
            type: type,
            amountPaisa: amountPaisa,
            itemDescription: itemDescription.trimmingCharacters(in: .whitespacesAndNewlines),
            timestamp: Date()
        )
        transactions.append(tx)
        saveToDisk()
    }

    func deleteTransaction(_ tx: LedgerTransaction) {
        transactions.removeAll { $0.id == tx.id }
        saveToDisk()
    }

    func saveShopProfile(_ profile: ShopProfile) {
        shopProfile = ShopProfile(
            shopName: profile.shopName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "मेरो किराना पसल" : profile.shopName.trimmingCharacters(in: .whitespacesAndNewlines),
            shopPhone: profile.shopPhone.trimmingCharacters(in: .whitespacesAndNewlines),
            shopAddress: profile.shopAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        saveToDisk()
    }

    func clearAllData() {
        customers = []
        transactions = []
        saveToDisk()
    }

    // MARK: - Share Text Generators

    func paymentReminderText(for summary: CustomerSummary) -> String {
        let amt = NepaliFormatter.formatCurrency(abs(summary.balancePaisa), language: language)
        let phoneLine = shopProfile.shopPhone.isEmpty ? "" : "\n📞 \(shopProfile.shopPhone)"
        if language == .nepali {
            if summary.balancePaisa > 0 {
                return "नमस्ते \(summary.customer.name) ज्यू,\n\n\(shopProfile.shopName) मा तपाईंको उधारो बाँकी रकम \(amt) रहेको जानकारी गराउँदछौं। सुविधा अनुसार भुक्तानी गरिदिनुहुन अनुरोध छ।\n\nधन्यवाद!\n— \(shopProfile.shopName)\(phoneLine)"
            } else {
                return "नमस्ते \(summary.customer.name) ज्यू,\n\n\(shopProfile.shopName) मा तपाईंको खाता हाल बराबर / अग्रिम (\(amt)) रहेको छ। धन्यवाद!\n— \(shopProfile.shopName)\(phoneLine)"
            }
        } else {
            if summary.balancePaisa > 0 {
                return "Namaste \(summary.customer.name),\n\nThis is a polite reminder from \(shopProfile.shopName) that your current udharo balance is \(amt). Kindly settle it at your convenience.\n\nThank you!\n— \(shopProfile.shopName)\(phoneLine)"
            } else {
                return "Namaste \(summary.customer.name),\n\nYour account with \(shopProfile.shopName) is currently settled / in advance (\(amt)). Thank you!\n— \(shopProfile.shopName)\(phoneLine)"
            }
        }
    }

    func statementText(for summary: CustomerSummary) -> String {
        let entries = entriesWithRunningBalance(for: summary.customer.id)
        let balStr = NepaliFormatter.formatCurrency(abs(summary.balancePaisa), language: language)
        var lines: [String] = [
            "================================",
            shopProfile.shopName
        ]
        if !shopProfile.shopPhone.isEmpty { lines.append("Phone: \(shopProfile.shopPhone)") }
        lines.append("--------------------------------")
        lines.append("Customer: \(summary.customer.name)")
        lines.append("Balance: \(balStr)")
        lines.append("--------------------------------")
        for e in entries {
            let dt = NepaliFormatter.formatDateTime(e.transaction.timestamp)
            let kind = e.transaction.type == .gaveCredit ? "Credit" : "Received"
            let amt = NepaliFormatter.formatCurrency(e.transaction.amountPaisa, language: language)
            let run = NepaliFormatter.formatCurrency(e.runningBalancePaisa, language: language)
            let desc = e.transaction.itemDescription.isEmpty ? "" : " (\(e.transaction.itemDescription))"
            lines.append("\(dt) | \(kind) \(amt)\(desc) | Bal: \(run)")
        }
        lines.append("================================")
        lines.append("Udharo Khata for Kirana (Sidhakura)")
        return lines.joined(separator: "\n")
    }

    // MARK: - Offline Codable JSON Persistence & Backup

    func exportBackupJSON() -> String {
        let snapshot = KhataDatabaseSnapshot(
            exportedAt: Date(),
            shopProfile: shopProfile,
            customers: customers,
            transactions: transactions
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(snapshot),
              let str = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return str
    }

    @discardableResult
    func importBackupJSON(_ raw: String) -> Bool {
        guard let data = raw.data(using: .utf8) else { return false }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let snapshot = try? decoder.decode(KhataDatabaseSnapshot.self, from: data) else {
            return false
        }
        self.shopProfile = snapshot.shopProfile
        self.customers = snapshot.customers
        self.transactions = snapshot.transactions
        saveToDisk()
        return true
    }

    private func saveToDisk() {
        let snapshot = KhataDatabaseSnapshot(
            exportedAt: Date(),
            shopProfile: shopProfile,
            customers: customers,
            transactions: transactions
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(snapshot) {
            try? data.write(to: storageURL, options: [.atomic])
        }
    }

    private func loadFromDisk() {
        guard let data = try? Data(contentsOf: storageURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let snapshot = try? decoder.decode(KhataDatabaseSnapshot.self, from: data) {
            self.shopProfile = snapshot.shopProfile
            self.customers = snapshot.customers
            self.transactions = snapshot.transactions
        }
    }

    func loadSampleKiranaData(persist: Bool = true) {
        let now = Date()
        let hour: TimeInterval = 3600
        let day: TimeInterval = 86400

        shopProfile = ShopProfile(
            shopName: "सगरमाथा किराना पसल",
            shopPhone: "9841223344",
            shopAddress: "बनेपा चोक, काभ्रे"
        )

        let c1 = Customer(name: "राम बहादुर श्रेष्ठ", phone: "9841556677", address: "नयाँ बानेश्वर", note: "नियमित ग्राहक", creditLimitPaisa: 15000_00)
        let c2 = Customer(name: "सीता देवी गुरुङ", phone: "9851234567", address: "कोटेश्वर", note: "महिनाको अन्तमा तिर्ने", creditLimitPaisa: 10000_00)
        let c3 = Customer(name: "हरि प्रसाद पौडेल", phone: "9803445566", address: "चाबहिल", note: "चिया पसल", creditLimitPaisa: 8000_00)
        let c4 = Customer(name: "कविता तामाङ", phone: "9849112233", address: "जोरपाटी", note: "", creditLimitPaisa: 5000_00)
        let c5 = Customer(name: "बिष्णु माया कार्की", phone: "9813778899", address: "बौद्ध", note: "अग्रिम जम्मा", creditLimitPaisa: nil)

        customers = [c1, c2, c3, c4, c5]
        transactions = [
            LedgerTransaction(customerId: c1.id, type: .gaveCredit, amountPaisa: 9500_00, itemDescription: "जिरा मसिनो चामल ३ बोरा", timestamp: now.addingTimeInterval(-6 * day)),
            LedgerTransaction(customerId: c1.id, type: .gaveCredit, amountPaisa: 4200_00, itemDescription: "सनफ्लावर तेल १ कार्टुन", timestamp: now.addingTimeInterval(-3 * day)),
            LedgerTransaction(customerId: c1.id, type: .receivedPayment, amountPaisa: 3000_00, itemDescription: "नगद भुक्तानी", timestamp: now.addingTimeInterval(-2 * day)),
            LedgerTransaction(customerId: c1.id, type: .gaveCredit, amountPaisa: 5750_00, itemDescription: "दाल, चिनी, मसला सामान", timestamp: now.addingTimeInterval(-3 * hour)),

            LedgerTransaction(customerId: c2.id, type: .gaveCredit, amountPaisa: 6350_00, itemDescription: "चामल २ बोरा, आटा ५ केजी", timestamp: now.addingTimeInterval(-5 * day)),
            LedgerTransaction(customerId: c2.id, type: .receivedPayment, amountPaisa: 1500_00, itemDescription: "ई-सेवा भुक्तानी", timestamp: now.addingTimeInterval(-2 * hour)),

            LedgerTransaction(customerId: c3.id, type: .gaveCredit, amountPaisa: 5200_00, itemDescription: "चियापत्ती, चिनी १० केजी", timestamp: now.addingTimeInterval(-4 * day)),
            LedgerTransaction(customerId: c3.id, type: .receivedPayment, amountPaisa: 2000_00, itemDescription: "नगद भुक्तानी", timestamp: now.addingTimeInterval(-1 * day)),

            LedgerTransaction(customerId: c4.id, type: .gaveCredit, amountPaisa: 2400_00, itemDescription: "किराना सामान", timestamp: now.addingTimeInterval(-7 * day)),
            LedgerTransaction(customerId: c4.id, type: .receivedPayment, amountPaisa: 2400_00, itemDescription: "पूर्ण भुक्तानी (QR)", timestamp: now.addingTimeInterval(-1 * day)),

            LedgerTransaction(customerId: c5.id, type: .receivedPayment, amountPaisa: 5000_00, itemDescription: "अग्रिम जम्मा", timestamp: now.addingTimeInterval(-3 * day)),
            LedgerTransaction(customerId: c5.id, type: .gaveCredit, amountPaisa: 3800_00, itemDescription: "चामल १ बोरा, तेल २ लि.", timestamp: now.addingTimeInterval(-5 * hour))
        ]
        if persist { saveToDisk() }
    }
}
