import Foundation
import SwiftUI

final class AppStore: ObservableObject {
    @Published var language: AppLanguage {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: "sk_language") }
    }
    @Published var checkedDocs: Set<String> {
        didSet { UserDefaults.standard.set(Array(checkedDocs), forKey: "sk_checked_docs") }
    }
    @Published var bookmarks: Set<String> {
        didSet { UserDefaults.standard.set(Array(bookmarks), forKey: "sk_bookmarks") }
    }

    init() {
        let isUITest = ProcessInfo.processInfo.arguments.contains("-UITesting")
        if isUITest {
            self.language = .en
            self.checkedDocs = ["ep1", "ep2", "ep3", "cd1", "cd2", "dl1"]
            self.bookmarks = ["epassport", "citizenship-descent", "driving-licence"]
        } else {
            let savedLang = UserDefaults.standard.string(forKey: "sk_language") ?? "NE"
            self.language = AppLanguage(rawValue: savedLang) ?? .ne
            let savedDocs = UserDefaults.standard.stringArray(forKey: "sk_checked_docs") ?? []
            self.checkedDocs = Set(savedDocs)
            let savedMarks = UserDefaults.standard.stringArray(forKey: "sk_bookmarks") ?? []
            self.bookmarks = Set(savedMarks)
        }
    }

    func toggleLanguage() {
        language = (language == .ne) ? .en : .ne
    }

    func toggleDoc(_ docId: String) {
        if checkedDocs.contains(docId) {
            checkedDocs.remove(docId)
        } else {
            checkedDocs.insert(docId)
        }
    }

    func resetChecklist(for service: GovService) {
        for doc in service.documents {
            checkedDocs.remove(doc.id)
        }
    }

    func toggleBookmark(_ serviceId: String) {
        if bookmarks.contains(serviceId) {
            bookmarks.remove(serviceId)
        } else {
            bookmarks.insert(serviceId)
        }
    }

    func isBookmarked(_ serviceId: String) -> Bool {
        bookmarks.contains(serviceId)
    }

    func checkedCount(for service: GovService) -> Int {
        service.documents.filter { checkedDocs.contains($0.id) }.count
    }

    func progress(for service: GovService) -> Double {
        guard !service.documents.isEmpty else { return 0 }
        return Double(checkedCount(for: service)) / Double(service.documents.count)
    }

    var activeChecklistServices: [GovService] {
        ServiceData.allServices.filter { checkedCount(for: $0) > 0 }
    }

    var bookmarkedServices: [GovService] {
        ServiceData.allServices.filter { bookmarks.contains($0.id) }
    }
}
