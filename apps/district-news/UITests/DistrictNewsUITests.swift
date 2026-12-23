import XCTest

final class DistrictNewsUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    /// Tabs render as a bottom tab bar on iPhone and a floating tab bar on iPadOS 26, where each tab
    /// item can appear more than once in the accessibility tree. Collect every match and tap the
    /// screen coordinate of the largest visible one instead of calling tap() on a query.
    private func tapTab(_ app: XCUIApplication, titles: [String]) {
        let format = titles.map { _ in "label == %@ OR identifier == %@" }.joined(separator: " OR ")
        let args: [Any] = titles.flatMap { [$0 as Any, $0 as Any] }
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
        XCTFail("Tab \(titles) not found")
    }

    @MainActor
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

    @MainActor
    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launch()
        sleep(3)
        return app
    }

    @MainActor
    func testCaptureScreenshots() throws {
        let app = launch()

        // 1. Morning Digest (Nepali default) with pinned districts
        capture(name: "01_morning_digest")

        // 2. Story reader
        let story = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "sidhakura.com")).firstMatch
        if story.waitForExistence(timeout: 8) {
            let f = story.frame
            app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0)).withOffset(CGVector(dx: f.midX, dy: f.midY)).tap()
            sleep(2)
            capture(name: "02_story_reader")
            let back = app.navigationBars.buttons.element(boundBy: 0)
            if back.exists {
                let bf = back.frame
                app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0)).withOffset(CGVector(dx: bf.midX, dy: bf.midY)).tap()
                sleep(1)
            }
        }

        // 3. Latest
        tapTab(app, titles: ["ताजा", "Latest"])
        sleep(1)
        capture(name: "03_latest_news")

        // 4. 7 provinces / 77 districts
        tapTab(app, titles: ["जिल्ला", "Districts"])
        sleep(1)
        capture(name: "04_provinces_districts")

        // 5. Saved
        tapTab(app, titles: ["सुरक्षित", "Saved"])
        sleep(1)
        capture(name: "05_saved_articles")

        // 6. More & settings, switch to English
        tapTab(app, titles: ["थप", "More"])
        sleep(1)
        capture(name: "06_settings_helplines")
        let lang = app.buttons["lang_toggle"].firstMatch
        if lang.exists {
            let lf = lang.frame
            app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0)).withOffset(CGVector(dx: lf.midX, dy: lf.midY)).tap()
            sleep(1)
            capture(name: "07_settings_english")
        }
    }

    @MainActor
    func testRealLaunchNoCrash() throws {
        // Launch without --uitesting so live sidhakura.com refresh, NewsParser.parseDetail, and ConsentAdsManager run.
        let app = XCUIApplication()
        app.launch()
        sleep(12)
        XCTAssertEqual(app.state, .runningForeground, "App should stay running in foreground after live launch refresh")
    }
}
