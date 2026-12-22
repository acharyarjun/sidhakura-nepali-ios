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

    @MainActor
    func testCaptureAppStoreScreenshots() throws {
        let app = XCUIApplication()
        app.launch()

        // 1. Home tab
        XCTAssertTrue(app.buttons["startDailyPracticeButton"].waitForExistence(timeout: 15))
        capture("01-home")

        // 2. Subjects tab
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 5))
        tabBar.buttons["Subjects"].tap()
        let mathRow = app.buttons["subject_math"]
        XCTAssertTrue(mathRow.waitForExistence(timeout: 10))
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
        tabBar.buttons["Model Sets"].tap()
        let firstSetBtn = app.buttons["startModelSet_set-full-a"]
        XCTAssertTrue(firstSetBtn.waitForExistence(timeout: 10))
        capture("04-model-sets")

        // 5. Progress tab
        tabBar.buttons["Progress"].tap()
        sleep(1)
        capture("05-progress")
    }
}
