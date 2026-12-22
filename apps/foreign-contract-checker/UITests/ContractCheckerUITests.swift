import XCTest

final class ContractCheckerUITests: XCTestCase {
    private let screenshotDir = "/tmp/fcc_screenshots"

    override func setUpWithError() throws {
        continueAfterFailure = false
        try FileManager.default.createDirectory(
            atPath: screenshotDir,
            withIntermediateDirectories: true,
            attributes: nil
        )
    }

    private func saveScreenshot(named name: String) {
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)

        let url = URL(fileURLWithPath: screenshotDir).appendingPathComponent("\(name).png")
        try? screenshot.pngRepresentation.write(to: url)
    }

    private func tapTab(_ app: XCUIApplication, title: String) {
        let tabBarBtn = app.tabBars.buttons[title]
        if tabBarBtn.waitForExistence(timeout: 3) {
            tabBarBtn.tap()
            return
        }
        let fallbackBtn = app.buttons[title].firstMatch
        if fallbackBtn.waitForExistence(timeout: 3) {
            fallbackBtn.tap()
        }
    }

    func testCaptureScreenshots() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-UITesting"]
        app.launch()

        // 1. Check Contract screen (preloaded with realistic contract & red flags)
        XCTAssertTrue(app.navigationBars["Check Contract"].waitForExistence(timeout: 10))
        sleep(1)
        saveScreenshot(named: "01_check_contract")

        // 2. Scan Contract tab + tap Sample Contract to show extracted OCR fields
        tapTab(app, title: "Scan")
        let sampleBtn = app.buttons["sample_ocr_button"]
        if sampleBtn.waitForExistence(timeout: 5) {
            sampleBtn.tap()
            sleep(1)
        }
        saveScreenshot(named: "02_scan_contract")

        // 3. Countries tab
        tapTab(app, title: "Countries")
        let qatarRow = app.buttons["country_row_qatar"]
        _ = qatarRow.waitForExistence(timeout: 5)
        sleep(1)
        saveScreenshot(named: "03_countries")

        // 4. Country Detail (Qatar)
        if qatarRow.exists {
            qatarRow.tap()
            sleep(1)
        }
        saveScreenshot(named: "04_country_detail")

        // 5. Saved & Info tab
        tapTab(app, title: "Saved")
        sleep(1)
        saveScreenshot(named: "05_saved_disclaimer")
    }
}
