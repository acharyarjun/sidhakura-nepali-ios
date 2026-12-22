import Foundation
import SwiftUI

struct AttendanceStats {
    var present = 0
    var absent = 0
    var late = 0
    var total: Int { present + absent + late }
    var percent: Double { total == 0 ? 0 : Double(present + late) * 100.0 / Double(total) }
}

struct MonthDue: Identifiable {
    var bsMonthIndex: Int
    var chargedPaisa: Int64
    var paidPaisa: Int64
    var id: Int { bsMonthIndex }
    var duePaisa: Int64 { max(0, chargedPaisa - paidPaisa) }
    var settled: Bool { duePaisa == 0 }
}

struct FeeStatus {
    var months: [MonthDue]
    var totalChargedPaisa: Int64
    var totalPaidPaisa: Int64
    var pendingPaisa: Int64 { max(0, totalChargedPaisa - totalPaidPaisa) }
    var advancePaisa: Int64 { max(0, totalPaidPaisa - totalChargedPaisa) }
    var unpaidMonths: [MonthDue] { months.filter { !$0.settled } }
}

struct RankedMark {
    var studentId: UUID
    var marks: Double
    var percent: Double
    var grade: String
    var rank: Int
}

enum TuitionMath {
    static func grade(_ percent: Double) -> String {
        switch percent {
        case 90...: return "A+"
        case 80..<90: return "A"
        case 70..<80: return "B+"
        case 60..<70: return "B"
        case 50..<60: return "C+"
        case 40..<50: return "C"
        case 35..<40: return "D"
        default: return "NG"
        }
    }

    static func rank(_ marks: [Mark], fullMarks: Double) -> [RankedMark] {
        let full = fullMarks <= 0 ? 100 : fullMarks
        let sorted = marks.sorted { $0.marks > $1.marks }
        var lastMarks: Double? = nil
        var lastRank = 0
        var out: [RankedMark] = []
        for (i, m) in sorted.enumerated() {
            let rank = (lastMarks != nil && m.marks == lastMarks!) ? lastRank : i + 1
            lastMarks = m.marks
            lastRank = rank
            let pct = min(100, max(0, m.marks / full * 100))
            out.append(RankedMark(studentId: m.studentId, marks: m.marks, percent: pct, grade: grade(pct), rank: rank))
        }
        return out
    }

    static func stats(_ recs: [AttendanceRecord]) -> AttendanceStats {
        AttendanceStats(
            present: recs.filter { $0.status == .present }.count,
            absent: recs.filter { $0.status == .absent }.count,
            late: recs.filter { $0.status == .late }.count
        )
    }

    static func methodLabel(_ m: PayMethod, _ lang: AppLanguage) -> String {
        switch m {
        case .esewa: return "eSewa"
        case .khalti: return "Khalti"
        case .bank: return lang == .nepali ? "बैंक" : "Bank"
        case .cash: return lang == .nepali ? "नगद" : "Cash"
        }
    }

    static func feeReminder(student: Student, pending: Int64, unpaidMonths: [String], institute: InstituteProfile, lang: AppLanguage) -> String {
        let amount = NepaliNumberFormatter.currency(pending, lang)
        let months = unpaidMonths.joined(separator: ", ")
        let phoneLine = institute.phone.isEmpty ? "" : "\n📞 \(institute.phone)"
        let greet = student.guardianName.isEmpty ? student.name : student.guardianName
        if lang == .nepali {
            if pending > 0 {
                return "नमस्ते \(greet) ज्यू,\n\n\(student.name) को ट्युसन शुल्क \(amount) बाँकी रहेको विनम्र जानकारी गराउँदछौं" +
                    (months.isEmpty ? "" : " (बाँकी महिना: \(months))") +
                    "।\nसुविधा अनुसार शुल्क भुक्तानी गरिदिनुहुन अनुरोध गर्दछौं।\n\nधन्यवाद!\n— \(institute.name)\(phoneLine)"
            }
            return "नमस्ते \(greet) ज्यू,\n\n\(student.name) को ट्युसन शुल्क पूरा भुक्तानी भएको छ। सहयोगको लागि धन्यवाद!\n— \(institute.name)\(phoneLine)"
        } else {
            if pending > 0 {
                return "Namaste \(greet),\n\nThis is a polite reminder that \(student.name)'s tuition fee of \(amount) is pending" +
                    (months.isEmpty ? "" : " (pending months: \(months))") +
                    ".\nKindly arrange the payment at your convenience.\n\nThank you!\n— \(institute.name)\(phoneLine)"
            }
            return "Namaste \(greet),\n\n\(student.name)'s tuition fees are fully paid. Thank you for your support!\n— \(institute.name)\(phoneLine)"
        }
    }

    static func receiptMessage(_ p: FeePayment, studentName: String, institute: String, lang: AppLanguage) -> String {
        let amount = NepaliNumberFormatter.currency(p.amountPaisa, lang)
        let month = NepaliCalendar.formatMonthIndex(p.bsMonthIndex, lang)
        let method = methodLabel(p.method, lang)
        if lang == .nepali {
            return "शुल्क रसिद \(p.receiptNo)\nविद्यार्थी: \(studentName)\nमहिना: \(month)\nरकम: \(amount) (\(method))\nधन्यवाद! — \(institute)"
        }
        return "Fee Receipt \(p.receiptNo)\nStudent: \(studentName)\nMonth: \(month)\nAmount: \(amount) (\(method))\nThank you! — \(institute)"
    }
}

final class TuitionStore: ObservableObject {
    @Published var language: AppLanguage = .nepali { didSet { UserDefaults.standard.set(language.rawValue, forKey: "tm_lang") } }
    @Published var theme: ThemePreference = .system { didSet { UserDefaults.standard.set(theme.rawValue, forKey: "tm_theme") } }
    @Published var institute = InstituteProfile()
    @Published var batches: [Batch] = []
    @Published var students: [Student] = []
    @Published var attendance: [AttendanceRecord] = []
    @Published var payments: [FeePayment] = []
    @Published var exams: [Exam] = []
    @Published var marks: [Mark] = []

    let isUITesting: Bool

    private var storageURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("tuition_manager_v1.json")
    }

    init() {
        let args = ProcessInfo.processInfo.arguments
        isUITesting = args.contains("--uitesting")
        if let l = UserDefaults.standard.string(forKey: "tm_lang"), let p = AppLanguage(rawValue: l) { language = p }
        if let t = UserDefaults.standard.string(forKey: "tm_theme"), let p = ThemePreference(rawValue: t) { theme = p }
        if isUITesting || args.contains("--sample-data") {
            loadSampleData(persist: false)
        } else if !loadFromDisk() {
            if !UserDefaults.standard.bool(forKey: "tm_sample_initialized") {
                loadSampleData(persist: true)
            }
        }
    }

    var today: Int { NepaliCalendar.todayEpochDay() }
    var currentMonthIndex: Int { NepaliCalendar.monthIndex(forEpochDay: today) }

    // MARK: Lookups
    func batch(_ id: UUID) -> Batch? { batches.first { $0.id == id } }
    func batchName(_ id: UUID) -> String { batch(id)?.name ?? "—" }
    func student(_ id: UUID) -> Student? { students.first { $0.id == id } }
    var activeStudents: [Student] { students.filter { $0.active } }
    func students(in batchId: UUID) -> [Student] { students.filter { $0.batchId == batchId && $0.active }.sorted { $0.name < $1.name } }

    func feeStatus(_ s: Student) -> FeeStatus {
        let start = NepaliCalendar.monthIndex(forEpochDay: s.joinEpochDay)
        let mine = payments.filter { $0.studentId == s.id }
        var months: [MonthDue] = []
        if currentMonthIndex >= start {
            for m in start...currentMonthIndex {
                let paid = mine.filter { $0.bsMonthIndex == m }.reduce(Int64(0)) { $0 + $1.amountPaisa }
                months.append(MonthDue(bsMonthIndex: m, chargedPaisa: s.monthlyFeePaisa, paidPaisa: paid))
            }
        }
        return FeeStatus(months: months, totalChargedPaisa: months.reduce(0) { $0 + $1.chargedPaisa }, totalPaidPaisa: mine.reduce(0) { $0 + $1.amountPaisa })
    }

    func attendanceStats(for s: Student) -> AttendanceStats { TuitionMath.stats(attendance.filter { $0.studentId == s.id }) }

    func collected(inMonth m: Int) -> Int64 { payments.filter { $0.bsMonthIndex == m }.reduce(0) { $0 + $1.amountPaisa } }

    // MARK: Mutations
    func saveBatch(_ b: Batch) {
        if let i = batches.firstIndex(where: { $0.id == b.id }) { batches[i] = b } else { batches.append(b) }
        persist()
    }

    func deleteBatch(_ b: Batch) {
        let sids = Set(students.filter { $0.batchId == b.id }.map { $0.id })
        let eids = Set(exams.filter { $0.batchId == b.id }.map { $0.id })
        students.removeAll { $0.batchId == b.id }
        attendance.removeAll { $0.batchId == b.id || sids.contains($0.studentId) }
        payments.removeAll { sids.contains($0.studentId) }
        marks.removeAll { eids.contains($0.examId) || sids.contains($0.studentId) }
        exams.removeAll { $0.batchId == b.id }
        batches.removeAll { $0.id == b.id }
        persist()
    }

    func saveStudent(_ s: Student) {
        if let i = students.firstIndex(where: { $0.id == s.id }) { students[i] = s } else { students.append(s) }
        persist()
    }

    func deleteStudent(_ s: Student) {
        students.removeAll { $0.id == s.id }
        attendance.removeAll { $0.studentId == s.id }
        payments.removeAll { $0.studentId == s.id }
        marks.removeAll { $0.studentId == s.id }
        persist()
    }

    func status(student: UUID, day: Int) -> AttStatus? {
        attendance.first { $0.studentId == student && $0.epochDay == day }?.status
    }

    func mark(student: Student, day: Int, status: AttStatus?) {
        attendance.removeAll { $0.studentId == student.id && $0.epochDay == day }
        if let st = status {
            attendance.append(AttendanceRecord(studentId: student.id, batchId: student.batchId, epochDay: day, status: st))
        }
        persist()
    }

    func markAllPresent(_ list: [Student], day: Int) {
        for s in list {
            attendance.removeAll { $0.studentId == s.id && $0.epochDay == day }
            attendance.append(AttendanceRecord(studentId: s.id, batchId: s.batchId, epochDay: day, status: .present))
        }
        persist()
    }

    @discardableResult
    func recordPayment(studentId: UUID, month: Int, amount: Int64, method: PayMethod, note: String) -> FeePayment {
        let year = NepaliCalendar.yearOf(monthIndex: month)
        let receipt = "TM-\(year)-" + String(format: "%04d", payments.count + 1)
        let p = FeePayment(studentId: studentId, bsMonthIndex: month, amountPaisa: amount, method: method, paidEpochDay: today, receiptNo: receipt, note: note)
        payments.append(p)
        persist()
        return p
    }

    func deletePayment(_ p: FeePayment) {
        payments.removeAll { $0.id == p.id }
        persist()
    }

    @discardableResult
    func saveExam(_ e: Exam) -> UUID {
        if let i = exams.firstIndex(where: { $0.id == e.id }) { exams[i] = e } else { exams.append(e) }
        persist()
        return e.id
    }

    func deleteExam(_ e: Exam) {
        marks.removeAll { $0.examId == e.id }
        exams.removeAll { $0.id == e.id }
        persist()
    }

    func setMark(exam: UUID, student: UUID, value: Double?) {
        marks.removeAll { $0.examId == exam && $0.studentId == student }
        if let v = value { marks.append(Mark(examId: exam, studentId: student, marks: v)) }
        persist()
    }

    func clearAll() {
        batches = []; students = []; attendance = []; payments = []; exams = []; marks = []
        UserDefaults.standard.set(true, forKey: "tm_sample_initialized")
        persist()
    }

    // MARK: Persistence
    private func snapshot() -> TuitionBackup {
        TuitionBackup(institute: institute, batches: batches, students: students, attendance: attendance, payments: payments, exams: exams, marks: marks)
    }

    func persist() {
        guard !isUITesting else { return }
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted]
        enc.dateEncodingStrategy = .iso8601
        if let data = try? enc.encode(snapshot()) { try? data.write(to: storageURL, options: .atomic) }
        if let d = try? JSONEncoder().encode(institute) { UserDefaults.standard.set(d, forKey: "tm_institute") }
    }

    @discardableResult
    private func loadFromDisk() -> Bool {
        guard let data = try? Data(contentsOf: storageURL) else { return false }
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        guard let b = try? dec.decode(TuitionBackup.self, from: data) else { return false }
        apply(b)
        return true
    }

    private func apply(_ b: TuitionBackup) {
        institute = b.institute
        batches = b.batches
        students = b.students
        attendance = b.attendance
        payments = b.payments
        exams = b.exams
        marks = b.marks
    }

    func exportBackupData() -> Data? {
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        enc.dateEncodingStrategy = .iso8601
        return try? enc.encode(snapshot())
    }

    func exportBackupFile() -> URL? {
        guard let data = exportBackupData() else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("tuition_manager_backup_\(Int(Date().timeIntervalSince1970)).json")
        do { try data.write(to: url); return url } catch { return nil }
    }

    func importBackup(data: Data) -> Bool {
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        guard let b = try? dec.decode(TuitionBackup.self, from: data), b.appId == "com.sidhakura.tuitionmanager" else { return false }
        apply(b)
        persist()
        return true
    }

    // MARK: Sample data
    func loadSampleData(persist shouldPersist: Bool = true) {
        let t = today
        institute = InstituteProfile(name: "सगरमाथा ट्युसन सेन्टर", phone: "01-4567890", address: "नयाँ बानेश्वर, काठमाडौं")
        let b1 = Batch(name: "SEE Math Morning", subject: "गणित (Mathematics)", timeLabel: "6:00 – 7:30 AM", defaultFeePaisa: 2500_00)
        let b2 = Batch(name: "+2 Physics Evening", subject: "Physics", timeLabel: "4:30 – 6:00 PM", defaultFeePaisa: 3500_00)
        let b3 = Batch(name: "Bridge Course English", subject: "English", timeLabel: "7:00 – 8:00 AM", defaultFeePaisa: 2000_00)
        batches = [b1, b2, b3]

        struct D { let n: String; let g: String; let p: String; let b: UUID; let fee: Int64; let ago: Int; var note: String = "" }
        let defs: [D] = [
            D(n: "आयुष श्रेष्ठ", g: "रमेश श्रेष्ठ", p: "9841112233", b: b1.id, fee: 2500_00, ago: 5),
            D(n: "प्रिया अधिकारी", g: "सीता अधिकारी", p: "9851223344", b: b1.id, fee: 2500_00, ago: 5),
            D(n: "रोहन गुरुङ", g: "बिनोद गुरुङ", p: "9803334455", b: b1.id, fee: 2000_00, ago: 4, note: "छात्रवृत्ति: रु. ५०० छुट"),
            D(n: "स्नेहा तामाङ", g: "माया तामाङ", p: "9849667788", b: b1.id, fee: 2500_00, ago: 3),
            D(n: "सुजन कार्की", g: "हरि कार्की", p: "9813556677", b: b1.id, fee: 2500_00, ago: 2),
            D(n: "अनिशा राई", g: "दीपक राई", p: "9860778899", b: b2.id, fee: 3500_00, ago: 6),
            D(n: "विकास थापा", g: "कृष्ण थापा", p: "9841889900", b: b2.id, fee: 3500_00, ago: 6),
            D(n: "नम्रता पौडेल", g: "गोविन्द पौडेल", p: "9851990011", b: b2.id, fee: 3500_00, ago: 4),
            D(n: "सन्दीप महर्जन", g: "रत्न महर्जन", p: "9801001122", b: b2.id, fee: 3000_00, ago: 3),
            D(n: "कृति शाही", g: "दीपा शाही", p: "9848112233", b: b2.id, fee: 3500_00, ago: 1),
            D(n: "अभिषेक बस्नेत", g: "टंक बस्नेत", p: "9818223344", b: b3.id, fee: 2000_00, ago: 3),
            D(n: "मनिका लामा", g: "फुर्वा लामा", p: "9808334455", b: b3.id, fee: 2000_00, ago: 3),
            D(n: "प्रज्ज्वल जोशी", g: "मुकुन्द जोशी", p: "9841445566", b: b3.id, fee: 2000_00, ago: 2),
            D(n: "सुष्मिता खड्का", g: "ईश्वर खड्का", p: "9851556677", b: b3.id, fee: 1500_00, ago: 1, note: "दाजुबहिनी छुट")
        ]
        var list: [(Student, D)] = []
        for d in defs {
            let join = t - d.ago * 30
            let s = Student(name: d.n, guardianName: d.g, guardianPhone: d.p, batchId: d.b, monthlyFeePaisa: d.fee, joinEpochDay: join, notes: d.note)
            list.append((s, d))
        }
        students = list.map { $0.0 }

        attendance = []
        var seed = 7
        for back in 0...20 {
            let day = t - back
            // skip Saturdays (Nepal weekly holiday): epoch day 0 = Thursday 1970-01-01, Saturday = day % 7 == 2
            if ((day % 7) + 7) % 7 == 2 { continue }
            for (idx, pair) in list.enumerated() {
                if pair.0.joinEpochDay > day { continue }
                seed = (seed * 31 + idx * 7 + back * 3) % 97
                let st: AttStatus = seed % 11 == 0 ? .absent : (seed % 7 == 0 ? .late : .present)
                attendance.append(AttendanceRecord(studentId: pair.0.id, batchId: pair.1.b, epochDay: day, status: st))
            }
        }

        payments = []
        let methods: [PayMethod] = [.cash, .esewa, .khalti, .bank]
        let cur = currentMonthIndex
        var seq = 0
        for (idx, pair) in list.enumerated() {
            let start = NepaliCalendar.monthIndex(forEpochDay: pair.0.joinEpochDay)
            if start > cur { continue }
            for m in start...cur {
                let isCurrent = m == cur
                let mode = (idx + (cur - m)) % 5
                var amount: Int64 = 0
                if !isCurrent { amount = mode != 4 ? pair.1.fee : pair.1.fee / 2 }
                else if mode <= 1 { amount = pair.1.fee }
                else if mode == 2 { amount = pair.1.fee / 2 }
                if amount <= 0 { continue }
                seq += 1
                let payDay = min(t, NepaliCalendar.bsToEpochDay(BsDate(year: NepaliCalendar.yearOf(monthIndex: m), month: NepaliCalendar.monthOf(monthIndex: m), day: 5)))
                payments.append(FeePayment(studentId: pair.0.id, bsMonthIndex: m, amountPaisa: amount, method: methods[(idx + m) % methods.count], paidEpochDay: payDay,
                                           receiptNo: "TM-\(NepaliCalendar.yearOf(monthIndex: m))-" + String(format: "%04d", seq)))
            }
        }

        exams = []
        marks = []
        let sets: [[Double]] = [[92, 81, 74, 66, 48], [88, 88, 79, 57, 39], [45, 38, 33, 29]]
        for (bi, b) in batches.enumerated() {
            let members = list.filter { $0.1.b == b.id }.map { $0.0 }
            let subj = ["Mathematics", "Physics", "English"][bi]
            let full: Double = bi == 2 ? 50 : 100
            let titles = ["Weekly Test 1", "Monthly Test – मंसिर"]
            for (ti, title) in titles.enumerated() {
                let e = Exam(batchId: b.id, title: title, subject: subj, fullMarks: full, epochDay: t - (14 - ti * 7))
                exams.append(e)
                for (i, s) in members.enumerated() {
                    let base = sets[bi][i % sets[bi].count]
                    let score = min(full, max(0, base - Double(ti * 3) + Double((i % 2) * 2)))
                    marks.append(Mark(examId: e.id, studentId: s.id, marks: score))
                }
            }
        }
        exams.sort { $0.epochDay > $1.epochDay }
        UserDefaults.standard.set(true, forKey: "tm_sample_initialized")
        if shouldPersist { persist() }
    }
}
