import XCTest

final class KalimatiPriceUITests: XCTestCase {
    private let screenshotDir = "/tmp/kp_screenshots"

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

        // 1. Price board (English, UI-testing)
        XCTAssertTrue(app.navigationBars["Prices"].waitForExistence(timeout: 15))
        sleep(2)
        saveScreenshot(named: "01_price_board")

        // 2. Commodity detail with trend chart
        let row = app.buttons["row_tomato-big-indian"].firstMatch
        if row.waitForExistence(timeout: 5) {
            row.tap()
            sleep(2)
            saveScreenshot(named: "02_tomato_detail_trend")
            let back = app.navigationBars.buttons.element(boundBy: 0)
            if back.exists { back.tap() }
            sleep(1)
        }

        // 3. Basket calculator
        tapTab(app, ["Basket"])
        sleep(1)
        saveScreenshot(named: "03_bazaar_basket")

        // 4. Watchlist
        tapTab(app, ["Watchlist"])
        sleep(1)
        saveScreenshot(named: "04_watchlist_alerts")

        // 5. Seasonal calendar
        tapTab(app, ["Season"])
        sleep(1)
        saveScreenshot(named: "05_seasonal_calendar")

        // 6. Info & disclaimer + Nepali toggle
        tapTab(app, ["Info"])
        sleep(1)
        let lang = app.buttons["lang_toggle"].firstMatch
        if lang.exists { lang.tap(); sleep(1) }
        saveScreenshot(named: "06_nepali_disclaimer")
    }
}
