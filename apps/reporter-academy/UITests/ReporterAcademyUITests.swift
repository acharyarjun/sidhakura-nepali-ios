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

    private func tapTab(app: XCUIApplication, index: Int, label: String) {
        let tabBarButtons = app.tabBars.buttons
        if tabBarButtons.count > index {
            let btn = tabBarButtons.element(boundBy: index)
            if btn.waitForExistence(timeout: 3) && btn.isHittable {
                btn.tap()
                return
            }
        }
        let byLabel = app.buttons[label].firstMatch
        if byLabel.waitForExistence(timeout: 5) {
            byLabel.tap()
            return
        }
        let predicate = NSPredicate(format: "label CONTAINS[c] %@", label)
        let matching = app.descendants(matching: .any).matching(predicate).firstMatch
        if matching.waitForExistence(timeout: 5) {
            matching.tap()
        }
    }

    func testCaptureAppStoreScreenshots() throws {
        let app = XCUIApplication()
        app.launch()

        // Wait for app to be running in foreground (works on both iPhone and iPadOS 18+/26)
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 15))
        sleep(2)

        // 1. Home tab
        captureScreenshot(name: "01-home.png", app: app)

        // 2. Modules tab
        tapTab(app: app, index: 1, label: "पाठ्यक्रम")
        sleep(1)
        captureScreenshot(name: "02-modules.png", app: app)

        // 3. Open first module and first lesson
        let module1 = app.buttons["moduleCard_1"].firstMatch
        if module1.waitForExistence(timeout: 5) {
            module1.tap()
            sleep(1)
            let lesson1 = app.buttons["lessonCard_1"].firstMatch
            if lesson1.waitForExistence(timeout: 5) {
                lesson1.tap()
                sleep(1)
            }
        }
        captureScreenshot(name: "03-lesson.png", app: app)

        // 4. Field Kit tab
        tapTab(app: app, index: 2, label: "फिल्ड किट")
        sleep(1)
        captureScreenshot(name: "04-field-kit.png", app: app)

        // 5. Quiz & Certificate tab
        tapTab(app: app, index: 3, label: "परीक्षा")
        sleep(1)
        captureScreenshot(name: "05-quiz.png", app: app)
    }
}
