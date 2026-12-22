import XCTest

final class WeddingNepalUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = true
    }

    /// Tab titles (Nepali default first, then English) and SF Symbol identifiers used by the tab items.
    private let tabs: [(titles: [String], symbol: String)] = [
        (["गृह", "Home"], "house.fill"),
        (["भेन्डर", "Vendors"], "building.2.fill"),
        (["तुलना", "Compare"], "rectangle.split.2x1.fill"),
        (["बजेट", "Budget"], "banknote.fill"),
        (["योजना", "Plan"], "checklist"),
        (["थप", "More"], "ellipsis.circle.fill")
    ]

    @MainActor
    func testCaptureScreenshots() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting", "--sample-data"]
        app.launch()
        sleep(3)

        capture(name: "01-home")

        tapTab(app, index: 1)
        sleep(1)
        capture(name: "02-vendor-guide")

        tapTab(app, index: 2)
        sleep(1)
        capture(name: "03-vendor-compare")

        tapTab(app, index: 3)
        sleep(1)
        capture(name: "04-budget")

        tapTab(app, index: 4)
        sleep(1)
        capture(name: "05-timeline")

        let guests = app.buttons["👥 पाहुना सूची"].firstMatch.exists ? app.buttons["👥 पाहुना सूची"].firstMatch : app.buttons["👥 Guest List"].firstMatch
        if guests.waitForExistence(timeout: 3) {
            guests.tap()
            sleep(1)
            capture(name: "06-guest-list")
        }

        tapTab(app, index: 5)
        sleep(1)
        capture(name: "07-settings-backup")
    }

    @MainActor
    func testVendorCategoryDetail() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting", "--sample-data"]
        app.launch()
        sleep(2)
        tapTab(app, index: 1)
        sleep(1)
        let row = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "पार्टी प्यालेस")).firstMatch
        if row.waitForExistence(timeout: 5) {
            row.tap()
            sleep(1)
            capture(name: "08-venue-detail")
        }
    }

    @MainActor
    func testLanguageToggle() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting", "--sample-data"]
        app.launch()
        sleep(2)
        let toggle = app.buttons["languageToggle"].firstMatch
        if toggle.waitForExistence(timeout: 5) {
            toggle.tap()
            sleep(1)
            capture(name: "09-home-english")
            toggle.tap()
        }
    }

    /// Tabs render as a bottom tab bar on iPhone and a floating tab bar on iPadOS 26, where each tab
    /// item can appear more than once in the accessibility tree, so tap the screen coordinate of the
    /// largest visible match instead of relying on a single element.
    ///
    /// On iPhone a tab bar shows at most 5 items. This app has 6 tabs, so on iPhone "योजना"/"Plan" and
    /// "थप" are moved into the system overflow "More" list; open that list when the tab itself is not
    /// visible. Only Nepali labels are matched directly (the UI-test launch language is Nepali).
    @MainActor
    private func tapTab(_ app: XCUIApplication, index: Int) {
        let nepali = tabs[index].titles[0]
        if tapVisible(app, titles: [nepali], timeout: 8) { return }
        // Not visible: try the iPhone overflow "More" list.
        if tapVisible(app, titles: ["More"], timeout: 4) {
            sleep(1)
            if tapVisible(app, titles: [nepali], timeout: 8, includeCells: true) { return }
        }
        if tapVisible(app, titles: tabs[index].titles, timeout: 4) { return }
        XCTFail("Tab \(tabs[index].titles) not found")
    }

    @MainActor
    private func tapVisible(_ app: XCUIApplication, titles: [String], timeout: TimeInterval, includeCells: Bool = false) -> Bool {
        let format = titles.map { _ in "label == %@ OR identifier == %@" }.joined(separator: " OR ")
        let args: [Any] = titles.flatMap { [$0 as Any, $0 as Any] }
        let predicate = NSPredicate(format: format, argumentArray: args)
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            var candidates: [XCUIElement] = []
            var queries: [XCUIElementQuery] = []
            if includeCells { queries.append(app.tables.cells.matching(predicate)) }
            queries.append(app.tabBars.buttons.matching(predicate))
            queries.append(app.buttons.matching(predicate))
            queries.append(app.otherElements.matching(predicate))
            if includeCells { queries.append(app.staticTexts.matching(predicate)) }
            for query in queries {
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
                return true
            }
            sleep(1)
        } while Date() < deadline
        return false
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
}
