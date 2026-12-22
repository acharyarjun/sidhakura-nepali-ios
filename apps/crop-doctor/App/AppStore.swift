import Foundation
import SwiftUI
import UIKit

@MainActor
final class AppStore: ObservableObject {
    @Published var lang: AppLanguage = .ne { didSet { UserDefaults.standard.set(lang.rawValue, forKey: "lang") } }
    @Published var bookmarks: Set<String> = [] { didSet { UserDefaults.standard.set(Array(bookmarks), forKey: "bookmarks") } }
    @Published var log: [FieldLogEntry] = [] { didSet { saveLog() } }

    @Published private(set) var crops: [Lookup] = []
    @Published private(set) var parts: [Lookup] = []
    @Published private(set) var types: [Lookup] = []
    @Published private(set) var tags: [Lookup] = []
    @Published private(set) var problems: [Problem] = []
    @Published private(set) var months: [MonthInfo] = []
    @Published private(set) var calendar: [CalendarEntry] = []
    @Published private(set) var guides: GuidesFile?

    init() {
        if let raw = UserDefaults.standard.string(forKey: "lang"), let l = AppLanguage(rawValue: raw) { lang = l }
        if let b = UserDefaults.standard.stringArray(forKey: "bookmarks") { bookmarks = Set(b) }
        loadContent()
        loadLog()
        if ProcessInfo.processInfo.arguments.contains("-UITesting") {
            lang = .ne
        }
    }

    func t(_ ne: String, _ en: String) -> String { lang == .ne ? ne : en }

    private func decode<T: Decodable>(_ name: String, as type: T.Type) -> T? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    private func loadContent() {
        if let s = decode("schema", as: SchemaFile.self) {
            crops = s.crops; parts = s.parts; types = s.types; tags = s.tags
        }
        problems = decode("problems", as: [Problem].self) ?? []
        if let c = decode("calendar", as: CalendarFile.self) { months = c.months; calendar = c.entries }
        guides = decode("guides", as: GuidesFile.self)
    }

    private var docs: URL { FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0] }
    private var logURL: URL { docs.appendingPathComponent("field_log.json") }
    var photoDir: URL {
        let d = docs.appendingPathComponent("field_photos", isDirectory: true)
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d
    }

    private func loadLog() {
        guard let data = try? Data(contentsOf: logURL) else { return }
        log = (try? JSONDecoder().decode([FieldLogEntry].self, from: data)) ?? []
    }

    private func saveLog() {
        if let data = try? JSONEncoder().encode(log) { try? data.write(to: logURL, options: .atomic) }
    }

    func savePhoto(_ image: UIImage) -> String? {
        let resized = image.cdResized(maxSide: 1600)
        guard let data = resized.jpegData(compressionQuality: 0.82) else { return nil }
        let name = "field_\(Int(Date().timeIntervalSince1970 * 1000)).jpg"
        do { try data.write(to: photoDir.appendingPathComponent(name), options: .atomic); return name } catch { return nil }
    }

    func photoImage(_ name: String?) -> UIImage? {
        guard let name = name else { return nil }
        return UIImage(contentsOfFile: photoDir.appendingPathComponent(name).path)
    }

    func deleteEntry(_ e: FieldLogEntry) {
        if let f = e.photoFile { try? FileManager.default.removeItem(at: photoDir.appendingPathComponent(f)) }
        log.removeAll { $0.id == e.id }
    }

    func toggleBookmark(_ id: String) {
        if bookmarks.contains(id) { bookmarks.remove(id) } else { bookmarks.insert(id) }
    }

    func cropName(_ id: String) -> String { crops.first { $0.id == id }?.name(lang) ?? id }
    func cropEmoji(_ id: String) -> String { crops.first { $0.id == id }?.emoji ?? "🌱" }
    func tagName(_ id: String) -> String { tags.first { $0.id == id }?.name(lang) ?? id }
    func partName(_ id: String) -> String { parts.first { $0.id == id }?.name(lang) ?? id }
    func typeName(_ id: String) -> String { types.first { $0.id == id }?.name(lang) ?? id }
    func problem(_ id: String?) -> Problem? { guard let id = id else { return nil }; return problems.first { $0.id == id } }

    var majorCropCount: Int { crops.filter { $0.id != "general" }.count }
}

extension UIImage {
    func cdResized(maxSide: CGFloat) -> UIImage {
        let m = max(size.width, size.height)
        guard m > maxSide else { return self }
        let scale = maxSide / m
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in draw(in: CGRect(origin: .zero, size: newSize)) }
    }
}
