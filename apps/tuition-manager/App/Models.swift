import Foundation

enum AppLanguage: String, Codable {
    case nepali = "ne"
    case english = "en"
}

enum ThemePreference: String, Codable, CaseIterable {
    case system, light, dark
}

enum AttStatus: String, Codable {
    case present = "P"
    case absent = "A"
    case late = "L"
}

enum PayMethod: String, Codable, CaseIterable {
    case cash = "CASH"
    case esewa = "ESEWA"
    case khalti = "KHALTI"
    case bank = "BANK"
}

struct Batch: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var subject: String = ""
    var timeLabel: String = ""
    var defaultFeePaisa: Int64 = 0
}

struct Student: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var guardianName: String = ""
    var guardianPhone: String = ""
    var batchId: UUID
    var monthlyFeePaisa: Int64 = 0
    /// Join date as days since 1970-01-01 (local calendar day).
    var joinEpochDay: Int
    var notes: String = ""
    var active: Bool = true
}

struct AttendanceRecord: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var studentId: UUID
    var batchId: UUID
    var epochDay: Int
    var status: AttStatus
}

struct FeePayment: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var studentId: UUID
    /// BS month key: year * 12 + (month - 1)
    var bsMonthIndex: Int
    var amountPaisa: Int64
    var method: PayMethod = .cash
    var paidEpochDay: Int
    var receiptNo: String = ""
    var note: String = ""
}

struct Exam: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var batchId: UUID
    var title: String
    var subject: String = ""
    var fullMarks: Double = 100
    var epochDay: Int
}

struct Mark: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var examId: UUID
    var studentId: UUID
    var marks: Double
}

struct InstituteProfile: Codable, Hashable {
    var name: String = "मेरो ट्युसन सेन्टर"
    var phone: String = ""
    var address: String = ""
}

struct TuitionBackup: Codable {
    var schemaVersion: Int = 1
    var appId: String = "com.sidhakura.tuitionmanager"
    var platform: String = "ios"
    var exportedAt: Date = Date()
    var institute: InstituteProfile
    var batches: [Batch]
    var students: [Student]
    var attendance: [AttendanceRecord]
    var payments: [FeePayment]
    var exams: [Exam]
    var marks: [Mark]
}
