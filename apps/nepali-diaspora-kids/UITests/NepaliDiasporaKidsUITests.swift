import XCTest

final class NepaliDiasporaKidsUITests: XCTestCase {
    private var app: XCUIApplication!
    private let screenshotDir = URL(fileURLWithPath: "/tmp/ndk-screenshots", isDirectory: true)

    override func setUpWithError() throws {
        continueAfterFailure = false
        try FileManager.default.createDirectory(at: screenshotDir, withIntermediateDirectories: true)
        app = XCUIApplication()
        app.launch()
    }

    func testCaptureAppStoreScreenshots() throws {
        // 1. Home / Play tab
        XCTAssertTrue(app.staticTexts["नमस्ते! Namaste!"].waitForExistence(timeout: 12))
        sleep(1)
        capture(named: "01_home")

        // 2. Alphabet tab
        tapTab("Alphabet")
        sleep(1)
        capture(named: "02_alphabet")

        // 3. Letter detail & finger-tracing canvas
        let firstLetter = app.buttons["letter_tile_v_a"]
        if firstLetter.waitForExistence(timeout: 6) {
            firstLetter.tap()
            sleep(1)
            capture(named: "03_letter_trace")
            let doneBtn = app.buttons["close_letter_sheet"]
            if doneBtn.waitForExistence(timeout: 4) {
                doneBtn.tap()
                sleep(1)
            }
        }

        // 4. Words & Numbers tab
        tapTab("Words")
        sleep(1)
        capture(named: "04_words_numbers")

        // 5. Mini Quiz tab
        tapTab("Quiz")
        sleep(1)
        capture(named: "05_quiz")
    }

    private func tapTab(_ title: String) {
        let tabBarBtn = app.tabBars.buttons[title]
        if tabBarBtn.waitForExistence(timeout: 3) {
            tabBarBtn.tap()
            return
        }
        let anyBtn = app.buttons[title].firstMatch
        if anyBtn.waitForExistence(timeout: 5) {
            anyBtn.tap()
            return
        }
        XCTFail("Could not find tab button named \(title)")
    }

    private func capture(named name: String) {
        let screenshot = XCUIScreen.main.screenshot()
        let data = screenshot.pngRepresentation
        let fileURL = screenshotDir.appendingPathComponent("\(name).png")
        try? data.write(to: fileURL)

        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
