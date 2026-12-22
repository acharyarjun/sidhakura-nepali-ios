import XCTest

final class TuitionManagerUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testCaptureScreenshots() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting", "--sample-data"]
        app.launch()
        sleep(3)

        // 1. Dashboard
        capture(name: "01-dashboard")

        // 2. Batches
        tapTab(app, index: 1, titles: ["ब्याच", "Batches"])
        sleep(1)
        capture(name: "02-batches")

        // 3. Students
        tapTab(app, index: 2, titles: ["विद्यार्थी", "Students"])
        sleep(1)
        capture(name: "03-students")

        // 4. Attendance
        tapTab(app, index: 3, titles: ["हाजिरी", "Attendance"])
        sleep(1)
        capture(name: "04-attendance")

        // 5. Fees
        tapTab(app, index: 4, titles: ["शुल्क", "Fees"])
        sleep(1)
        capture(name: "05-fees")

        // 6. More / Results
        tapTab(app, index: 5, titles: ["थप", "More"])
        sleep(1)
        capture(name: "06-results")
    }

    @MainActor
    func testStudentDetailAndPaymentFlow() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting", "--sample-data"]
        app.launch()
        sleep(2)
        tapTab(app, index: 2, titles: ["विद्यार्थी", "Students"])
        sleep(1)
        let row = app.cells.containing(NSPredicate(format: "label CONTAINS %@", "अनिशा")).firstMatch
        if row.waitForExistence(timeout: 5) {
            row.tap()
            sleep(1)
            capture(name: "07-student-detail")
        }
    }

    /// Tabs render as a bottom tab bar on iPhone and a floating tab bar on iPadOS 26, where each tab
    /// item can appear more than once in the accessibility tree. Querying a single element can fail
    /// with "Multiple matching elements", so collect every match and tap the screen coordinate of
    /// the largest visible one instead.
    ///
    /// On iPhone a tab bar shows at most 5 items. This app has 6 tabs, so on iPhone "शुल्क"/"Fees" and
    /// "थप"/"More" are moved into the system overflow "More" list; open that list when the tab itself
    /// is not visible. Only Nepali labels are matched directly so the app's own "More" tab is never
    /// confused with the system overflow button (the UI-test launch language is Nepali).
    @MainActor
    private func tapTab(_ app: XCUIApplication, index: Int, titles: [String]) {
        if tapVisible(app, titles: [titles[0]], timeout: 8) { return }
        // Not visible: try the iPhone overflow "More" list.
        if tapVisible(app, titles: ["More", "थप"], timeout: 4) {
            sleep(1)
            if tapVisible(app, titles: [titles[0]], timeout: 8, includeCells: true) { return }
        }
        if tapVisible(app, titles: titles, timeout: 4) { return }
        XCTFail("Tab \(titles) not found")
    }

    @MainActor
    private func tapVisible(_ app: XCUIApplication, titles: [String], timeout: TimeInterval, includeCells: Bool = false) -> Bool {
        let names = titles
        let format = names.map { _ in "label == %@ OR identifier == %@" }.joined(separator: " OR ")
        let args: [Any] = names.flatMap { [$0 as Any, $0 as Any] }
        let predicate = NSPredicate(format: format, argumentArray: args)
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            var candidates: [XCUIElement] = []
            var queries: [XCUIElementQuery] = []
            if includeCells { queries.append(app.tables.cells.matching(predicate)) }
            queries.append(app.tabBars.buttons.matching(predicate))
            queries.append(app.buttons.matching(predicate))
            queries.append(app.otherElements.matching(predicate))
            if includeCells { queries.append(app.staticTexts.matching(predicate)) }
            for query in queries {
                let all = query.allElementsBoundByIndex
                if !all.isEmpty {
                    candidates = all
                    break
                }
            }
            let visible = candidates.filter { !$0.frame.isEmpty && $0.frame.width > 1 && $0.frame.height > 1 }
            if let best = visible.max(by: { $0.frame.width * $0.frame.height < $1.frame.width * $1.frame.height }) {
                let frame = best.frame
                let origin = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))
                origin.withOffset(CGVector(dx: frame.midX, dy: frame.midY)).tap()
                sleep(1)
                return true
            }
            sleep(1)
        } while Date() < deadline
        return false
    }

    @MainActor
    private func capture(name: String) {
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)

        if let dir = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !dir.isEmpty {
            let url = URL(fileURLWithPath: dir).appendingPathComponent("\(name).png")
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            try? screenshot.pngRepresentation.write(to: url)
        }
    }
}
