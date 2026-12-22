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

    /// Tabs render as a bottom tab bar on iPhone and as a top tab bar / floating bar on iPad (iPadOS 18+),
    /// so search several element types by label.
    private func tabElement(_ app: XCUIApplication, _ name: String) -> XCUIElement {
        let candidates: [XCUIElement] = [
            app.tabBars.buttons[name],
            app.buttons[name],
            app.segmentedControls.buttons[name],
            app.cells[name],
            app.otherElements[name],
            app.staticTexts[name]
        ]
        for c in candidates where c.exists {
            return c
        }
        let predicate = NSPredicate(format: "label == %@ OR identifier == %@", name, name)
        return app.descendants(matching: .any).matching(predicate).firstMatch
    }

    private func tapTab(_ app: XCUIApplication, _ name: String) {
        let deadline = Date().addingTimeInterval(15)
        while Date() < deadline {
            let el = tabElement(app, name)
            if el.exists {
                // iPadOS 26 floating tab bar nests a button inside a cell with the same label,
                // so a plain tap() fails with "Multiple matching elements". Coordinate taps avoid that.
                el.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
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
            bookmarkBtn.tap()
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
