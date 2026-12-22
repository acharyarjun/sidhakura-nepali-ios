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

    @MainActor
    /// Tabs render as a bottom tab bar on iPhone and a floating tab bar on iPadOS 26, where each tab
    /// item can appear more than once in the accessibility tree. Querying a single element can fail
    /// with "Multiple matching elements", so collect every match and tap the screen coordinate of
    /// the largest visible one instead.
    @MainActor
    private func tapTab(_ app: XCUIApplication, index: Int, titles: [String]) {
        let names = titles
        let format = names.map { _ in "label == %@ OR identifier == %@" }.joined(separator: " OR ")
        let args: [Any] = names.flatMap { [$0 as Any, $0 as Any] }
        let predicate = NSPredicate(format: format, argumentArray: args)
        let deadline = Date().addingTimeInterval(20)
        while Date() < deadline {
            var candidates: [XCUIElement] = []
            for query in [app.tabBars.buttons.matching(predicate),
                          app.buttons.matching(predicate),
                          app.cells.matching(predicate),
                          app.otherElements.matching(predicate)] {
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
                return
            }
            sleep(1)
        }
        XCTFail("Tab \(names) not found")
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
