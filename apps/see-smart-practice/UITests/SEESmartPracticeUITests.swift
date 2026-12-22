import XCTest

final class SEESmartPracticeUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func capture(_ name: String) {
        sleep(1)
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "\(name).png"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// Tabs render as a bottom tab bar on iPhone and a floating tab bar on iPadOS 26, where each tab
    /// item appears twice in the accessibility tree (cell + nested button with the same label).
    /// Querying a single element then fails with "Multiple matching elements", so collect every
    /// match and tap the screen coordinate of the largest visible one instead.
    private func tapTab(_ app: XCUIApplication, _ name: String) {
        let predicate = NSPredicate(format: "label == %@ OR identifier == %@", name, name)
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
        capture("debug-missing-tab-\(name)")
        XCTFail("Tab '\(name)' not found")
    }

    @MainActor
    func testCaptureAppStoreScreenshots() throws {
        let app = XCUIApplication()
        app.launch()

        // 1. Home tab
        XCTAssertTrue(app.buttons["startDailyPracticeButton"].waitForExistence(timeout: 20))
        capture("01-home")

        // 2. Subjects tab
        tapTab(app, "Subjects")
        let mathRow = app.buttons["subject_math"]
        if !mathRow.waitForExistence(timeout: 10) {
            capture("debug-subjects")
            XCTFail("Subjects list not shown")
        }
        capture("02-subjects")

        // 3. Open Compulsory Mathematics -> Practice first chapter -> answer & bookmark
        mathRow.tap()
        let practiceBtn = app.buttons["practice_math-sets"]
        XCTAssertTrue(practiceBtn.waitForExistence(timeout: 10))
        practiceBtn.tap()

        let firstOption = app.buttons["option_0"]
        XCTAssertTrue(firstOption.waitForExistence(timeout: 10))
        firstOption.tap()

        let bookmarkBtn = app.buttons["bookmarkQuestionButton"]
        if bookmarkBtn.waitForExistence(timeout: 3) {
            bookmarkBtn.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        capture("03-chapter-practice")

        // 4. Model Sets tab
        tapTab(app, "Model Sets")
        let firstSetBtn = app.buttons["startModelSet_set-full-a"]
        XCTAssertTrue(firstSetBtn.waitForExistence(timeout: 10))
        capture("04-model-sets")

        // 5. Progress tab
        tapTab(app, "Progress")
        sleep(1)
        capture("05-progress")
    }
}
