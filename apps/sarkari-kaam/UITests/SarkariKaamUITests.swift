import XCTest

final class SarkariKaamUITests: XCTestCase {
    private let screenshotDir = "/tmp/sk_screenshots"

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

    /// Tabs render as a bottom tab bar on iPhone and a floating tab bar on iPadOS 26, where each tab
    /// item can appear more than once in the accessibility tree. Querying a single element can fail
    /// with "Multiple matching elements", so collect every match and tap the screen coordinate of
    /// the largest visible one instead.
    private func tapTab(_ app: XCUIApplication, _ names: [String]) {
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

        // 1. Guides Home (English)
        XCTAssertTrue(app.navigationBars["Sarkari Kaam Guide"].waitForExistence(timeout: 10))
        sleep(1)
        saveScreenshot(named: "01_guides_home")

        // 2. Service Detail (e-Passport with interactive checklist)
        let passportRow = app.buttons["service_row_epassport"].firstMatch
        if passportRow.waitForExistence(timeout: 5) {
            passportRow.tap()
            sleep(1)
        }
        saveScreenshot(named: "02_epassport_checklist")

        // 3. Switch to Nepali language inside detail view
        let backBtn = app.navigationBars.buttons.firstMatch
        if backBtn.exists { backBtn.tap() }
        sleep(1)

        // 4. My Checklists tab
        tapTab(app, ["Checklists"])
        sleep(1)
        saveScreenshot(named: "03_my_checklists")

        // 5. Saved tab
        tapTab(app, ["Saved"])
        sleep(1)
        saveScreenshot(named: "04_saved_guides")

        // 6. Info & Disclaimer tab
        tapTab(app, ["Info"])
        sleep(1)
        saveScreenshot(named: "05_disclaimer_portals")
    }
}
