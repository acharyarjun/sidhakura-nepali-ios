import XCTest

final class WeddingNepalUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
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

    /// Screen-coordinate tab tap: works with the classic bottom tab bar and the iPadOS floating tab bar.
    @MainActor
    private func tapTab(_ app: XCUIApplication, index: Int) {
        let info = tabs[index]
        // 1. Prefer a real hittable element if one is found by title or symbol.
        var candidates: [XCUIElement] = []
        for title in info.titles {
            candidates.append(app.tabBars.buttons[title].firstMatch)
            candidates.append(app.buttons[title].firstMatch)
        }
        candidates.append(app.buttons[info.symbol].firstMatch)
        for c in candidates where c.exists && c.isHittable {
            c.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            return
        }
        // 2. Fall back to the frame of the tab bar / any matching element, tapped by coordinate.
        for c in candidates where c.exists {
            c.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            return
        }
        let tabBar = app.tabBars.firstMatch
        if tabBar.exists {
            let dx = (CGFloat(index) + 0.5) / CGFloat(tabs.count)
            tabBar.coordinate(withNormalizedOffset: CGVector(dx: dx, dy: 0.5)).tap()
            return
        }
        // 3. Last resort: classic iPhone bottom bar position.
        let dx = (CGFloat(index) + 0.5) / CGFloat(tabs.count)
        app.coordinate(withNormalizedOffset: CGVector(dx: dx, dy: 0.96)).tap()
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
