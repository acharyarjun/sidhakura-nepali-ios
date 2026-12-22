import XCTest

final class LokSewaDailyUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testCaptureScreenshots() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launch()

        // 1. Home (Nepali)
        sleep(2)
        capture(name: "01-home")

        // 2. Current Affairs tab
        tapTab(app: app, index: 1, titleNe: "समसामयिक", titleEn: "Current Affairs")
        sleep(1)
        capture(name: "02-current-affairs")

        // 3. Practice tab
        tapTab(app: app, index: 2, titleNe: "अभ्यास", titleEn: "Practice")
        sleep(1)
        capture(name: "03-practice")

        // 4. Open first Quiz Set & answer first question to show instant explanation
        let firstSet = app.buttons["quizSet_set-kharidar-gk"]
        if firstSet.waitForExistence(timeout: 5) {
            firstSet.tap()
            sleep(1)
            let correctOption = app.buttons["quizOption_1"]
            if correctOption.waitForExistence(timeout: 5) {
                correctOption.tap()
                sleep(1)
            }
            capture(name: "04-quiz-session")

            let backButton = app.navigationBars.buttons.element(boundBy: 0)
            if backButton.exists {
                backButton.tap()
                sleep(1)
            }
        }

        // 5. Progress tab
        tapTab(app: app, index: 3, titleNe: "प्रगति", titleEn: "Progress")
        sleep(1)
        capture(name: "05-progress")
    }

    private func tapTab(app: XCUIApplication, index: Int, titleNe: String, titleEn: String) {
        let tabBarBtn = app.tabBars.buttons.element(boundBy: index)
        if tabBarBtn.exists && tabBarBtn.isHittable {
            tabBarBtn.tap()
            return
        }
        let neBtn = app.buttons[titleNe].firstMatch
        if neBtn.exists {
            neBtn.tap()
            return
        }
        let enBtn = app.buttons[titleEn].firstMatch
        if enBtn.exists {
            enBtn.tap()
        }
    }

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
