import XCTest

final class ReporterAcademyUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func captureScreenshot(name: String, app: XCUIApplication) {
        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testCaptureAppStoreScreenshots() throws {
        let app = XCUIApplication()
        app.launch()

        // 1. Home tab
        XCTAssertTrue(app.tabBars.firstMatch.waitForExistence(timeout: 10))
        sleep(2)
        captureScreenshot(name: "01-home.png", app: app)

        // 2. Modules tab
        let tabButtons = app.tabBars.buttons
        XCTAssertGreaterThanOrEqual(tabButtons.count, 4)
        tabButtons.element(boundBy: 1).tap()
        sleep(1)
        captureScreenshot(name: "02-modules.png", app: app)

        // 3. Open first module and first lesson
        let module1 = app.buttons["moduleCard_1"]
        if module1.waitForExistence(timeout: 5) {
            module1.tap()
            sleep(1)
            let lesson1 = app.buttons["lessonCard_1"]
            if lesson1.waitForExistence(timeout: 5) {
                lesson1.tap()
                sleep(1)
            }
        }
        captureScreenshot(name: "03-lesson.png", app: app)

        // 4. Field Kit tab
        tabButtons.element(boundBy: 2).tap()
        sleep(1)
        captureScreenshot(name: "04-field-kit.png", app: app)

        // 5. Quiz & Certificate tab
        tabButtons.element(boundBy: 3).tap()
        sleep(1)
        captureScreenshot(name: "05-quiz.png", app: app)
    }
}
