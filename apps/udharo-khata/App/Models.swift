import Foundation

enum AppLanguage: String, Codable, CaseIterable, Identifiable {
    case nepali = "ne"
    case english = "en"
    var id: String { rawValue }
}

enum CustomerFilter: String, CaseIterable, Identifiable {
    case all
    case toReceive
    case toGive
    case settled
    var id: String { rawValue }
}

enum TxType: String, Codable {
    case gaveCredit = "GAVE_CREDIT"
    case receivedPayment = "RECEIVED_PAYMENT"
}

struct Customer: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var phone: String = ""
    var address: String = ""
    var note: String = ""
    var creditLimitPaisa: Int64? = nil
    var createdAt: Date = Date()
}

struct LedgerTransaction: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var customerId: UUID
    var type: TxType
    var amountPaisa: Int64
    var itemDescription: String = ""
    var timestamp: Date = Date()
}

struct CustomerSummary: Identifiable, Hashable {
    let customer: Customer
    let balancePaisa: Int64
    let lastActivity: Date?
    let transactionCount: Int

    var id: UUID { customer.id }

    var isOverCreditLimit: Bool {
        guard let limit = customer.creditLimitPaisa, limit > 0 else { return false }
        return balancePaisa > limit
    }
}

struct TransactionWithRunningBalance: Identifiable {
    let transaction: LedgerTransaction
    let runningBalancePaisa: Int64
    var id: UUID { transaction.id }
}

struct ShopProfile: Codable, Equatable {
    var shopName: String = "मेरो किराना पसल"
    var shopPhone: String = ""
    var shopAddress: String = ""
}

struct KhataDatabaseSnapshot: Codable {
    var schemaVersion: Int = 1
    var appId: String = "com.sidhakura.udharokhata"
    var exportedAt: Date = Date()
    var shopProfile: ShopProfile = ShopProfile()
    var customers: [Customer] = []
    var transactions: [LedgerTransaction] = []
}
