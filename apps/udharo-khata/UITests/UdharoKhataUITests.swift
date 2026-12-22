import XCTest

final class UdharoKhataUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testCaptureScreenshots() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting", "--sample-data"]
        app.launch()

        // 1. Home Dashboard (Nepali with sample Kirana data)
        sleep(2)
        capture(name: "01-home")

        // 2. Open first customer ledger
        let firstCustomer = app.buttons["customerRow_राम बहादुर श्रेष्ठ"].firstMatch
        if firstCustomer.waitForExistence(timeout: 5) {
            firstCustomer.tap()
            sleep(1)
            capture(name: "02-customer-ledger")

            // 3. Open 1-tap Gave Credit entry sheet
            let creditBtn = app.buttons["gaveCreditButton"].firstMatch
            if creditBtn.waitForExistence(timeout: 3) {
                creditBtn.tap()
                sleep(1)
                capture(name: "03-add-transaction")
                let cancelBtn = app.navigationBars.buttons.firstMatch
                if cancelBtn.exists { cancelBtn.tap() }
                sleep(1)
            }

            let backBtn = app.navigationBars.buttons.firstMatch
            if backBtn.exists { backBtn.tap() }
            sleep(1)
        }

        // 4. Reports tab
        tapTab(app, ["रिपोर्ट", "Reports"])
        sleep(1)
        capture(name: "04-reports")

        // 5. Settings & Backup tab
        tapTab(app, ["सेटिङ", "Settings"])
        sleep(1)
        capture(name: "05-settings")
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
