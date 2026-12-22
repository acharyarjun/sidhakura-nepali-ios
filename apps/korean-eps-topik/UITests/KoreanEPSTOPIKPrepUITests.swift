import XCTest

final class KoreanEPSTOPIKPrepUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testCaptureAppStoreScreenshots() throws {
        let app = XCUIApplication()
        app.launch()

        let outDir = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] ?? "/tmp/eps_screenshots/default"
        try FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

        func capture(_ name: String) throws {
            sleep(2)
            let shot = XCUIScreen.main.screenshot()
            let data = shot.pngRepresentation
            let fileURL = URL(fileURLWithPath: outDir).appendingPathComponent("\(name).png")
            try data.write(to: fileURL)

            let attachment = XCTAttachment(screenshot: shot)
            attachment.name = name
            attachment.lifetime = .keepAlways
            add(attachment)
        }

        func tapTab(label: String, index: Int) {
            let tabBarButton = app.tabBars.buttons[label].firstMatch
            if tabBarButton.waitForExistence(timeout: 3), tabBarButton.isHittable {
                tabBarButton.tap()
                return
            }
            let anyButton = app.buttons[label].firstMatch
            if anyButton.waitForExistence(timeout: 3), anyButton.isHittable {
                anyButton.tap()
                return
            }
            let indexed = app.tabBars.buttons.element(boundBy: index)
            if indexed.waitForExistence(timeout: 3), indexed.isHittable {
                indexed.tap()
            }
        }

        // Wait for app root UI
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10))
        sleep(2)

        // 1. Home tab
        try capture("01-home")

        // 2. Learn tab (Hangul Basics)
        tapTab(label: "सिक्नुहोस्", index: 1)
        try capture("02-learn-hangul")

        // 3. Practice tab (Listening)
        tapTab(label: "अभ्यास", index: 2)
        try capture("03-practice-listening")

        // 4. Mock Test tab
        tapTab(label: "परीक्षा", index: 3)
        try capture("04-mock-tests")

        // 5. Progress tab
        tapTab(label: "प्रगति", index: 4)
        try capture("05-progress")
    }
}
