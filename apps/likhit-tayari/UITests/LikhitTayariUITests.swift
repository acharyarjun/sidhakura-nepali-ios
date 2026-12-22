import XCTest

final class LikhitTayariUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func saveScreenshot(named name: String) {
        let dir = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"] ?? "/tmp/likhit_screenshots"
        try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        let shot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        let url = URL(fileURLWithPath: dir).appendingPathComponent("\(name).png")
        try? shot.pngRepresentation.write(to: url)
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
        app.launchArguments = ["-UITesting", "-English"]
        app.launch()

        sleep(1)
        saveScreenshot(named: "01_home_dashboard")

        tapTab(app, ["Practice"])
        sleep(1)
        saveScreenshot(named: "02_topic_practice")

        tapTab(app, ["Mock"])
        sleep(1)
        saveScreenshot(named: "03_mock_exam")

        tapTab(app, ["Signs"])
        sleep(1)
        saveScreenshot(named: "04_traffic_signs")

        tapTab(app, ["Trial"])
        sleep(1)
        saveScreenshot(named: "05_trial_guide")
    }
}
