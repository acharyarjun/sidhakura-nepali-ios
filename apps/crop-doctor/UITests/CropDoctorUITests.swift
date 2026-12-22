import XCTest

final class CropDoctorUITests: XCTestCase {
    private let screenshotDir = "/tmp/cd_screenshots"

    override func setUpWithError() throws {
        continueAfterFailure = false
        try FileManager.default.createDirectory(atPath: screenshotDir, withIntermediateDirectories: true, attributes: nil)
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

    /// Tabs render as a bottom tab bar on iPhone and a floating tab bar on iPadOS 26, where each tab
    /// item can appear more than once in the accessibility tree. Querying a single element can fail
    /// with "Multiple matching elements", so collect every match and tap the screen coordinate of
    /// the largest visible one instead.
    private func tapTab(_ app: XCUIApplication, ne: String, en: String) {
        let names = [ne, en]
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

    func testCaptureScreenshots() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-UITesting"]
        app.launch()

        // 1. Library (Nepali default)
        XCTAssertTrue(app.navigationBars.firstMatch.waitForExistence(timeout: 15))
        sleep(2)
        saveScreenshot(named: "01_library")

        // 2. Problem detail: Rice Blast
        let row = app.buttons["problem_row_rice_blast"].firstMatch
        if row.waitForExistence(timeout: 5) {
            row.tap()
            sleep(1)
        } else {
            let cell = app.cells.firstMatch
            if cell.exists { cell.tap(); sleep(1) }
        }
        saveScreenshot(named: "02_rice_blast_detail")
        let back = app.navigationBars.buttons.element(boundBy: 0)
        if back.exists { back.tap() }
        sleep(1)

        // 3. Symptom checker with paddy + diamond/spots
        tapTab(app, ne: "लक्षण जाँच", en: "Diagnose")
        sleep(1)
        let paddy = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "धान")).firstMatch
        if paddy.waitForExistence(timeout: 3) { paddy.tap() }
        let leaf = app.buttons["पात"].firstMatch
        if leaf.exists { leaf.tap() }
        for id in ["symptom_diamond", "symptom_spots"] {
            let b = app.buttons[id].firstMatch
            if b.waitForExistence(timeout: 3) { b.tap() }
        }
        sleep(1)
        app.swipeUp()
        sleep(1)
        saveScreenshot(named: "03_symptom_checker")

        // 4. Tools: spray calculator
        tapTab(app, ne: "औजार", en: "Tools")
        sleep(1)
        saveScreenshot(named: "04_spray_calculator")

        // 5. Crop calendar
        let cal = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "पात्रो")).firstMatch
        if cal.waitForExistence(timeout: 3) { cal.tap(); sleep(1) }
        saveScreenshot(named: "05_crop_calendar")

        // 6. Field log
        tapTab(app, ne: "डायरी", en: "Field Log")
        sleep(1)
        saveScreenshot(named: "06_field_log")

        // 7. Info / disclaimer
        tapTab(app, ne: "जानकारी", en: "Info")
        sleep(1)
        saveScreenshot(named: "07_disclaimer")
    }
}
