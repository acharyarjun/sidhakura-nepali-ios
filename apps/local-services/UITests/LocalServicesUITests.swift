import XCTest
import UIKit

final class LocalServicesUITests: XCTestCase {
    private let screenshotDir = "/tmp/ls_screenshots"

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
        var dir = screenshotDir
        if let env = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !env.isEmpty { dir = env }
        try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        let url = URL(fileURLWithPath: dir).appendingPathComponent("\(name).png")
        try? screenshot.pngRepresentation.write(to: url)
    }

    /// Coordinate-safe tab navigation that never depends on tab-bar element hittability.
    /// - iPhone: taps the bottom tab bar by screen coordinate.
    /// - iPad (iPadOS 18+/26 floating tab bar at the top): taps the tab by title when it sits in the top strip,
    ///   otherwise taps an estimated position inside the centred floating tab bar.
    private func tapTab(_ app: XCUIApplication, index: Int, count: Int, titles: [String]) {
        let win = app.windows.firstMatch
        let frame = win.frame
        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        let origin = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))

        if isPad {
            for t in titles {
                let matches = app.buttons.matching(NSPredicate(format: "label == %@", t))
                for i in 0..<matches.count {
                    let b = matches.element(boundBy: i)
                    if b.exists && b.frame.midY < frame.height * 0.15 && b.frame.width > 0 {
                        let dx = b.frame.midX - frame.minX
                        let dy = b.frame.midY - frame.minY
                        origin.withOffset(CGVector(dx: dx, dy: dy)).tap()
                        return
                    }
                }
            }
            let tabWidth: CGFloat = 120
            let total = tabWidth * CGFloat(count)
            let x = (frame.width - total) / 2 + tabWidth * (CGFloat(index) + 0.5)
            origin.withOffset(CGVector(dx: x, dy: 50)).tap()
            return
        }
        let x = (CGFloat(index) + 0.5) / CGFloat(count)
        app.coordinate(withNormalizedOffset: CGVector(dx: x, dy: 0.96)).tap()
    }

    private func goToTab(_ app: XCUIApplication, index: Int, titles: [String], verify: () -> Bool) {
        tapTab(app, index: index, count: 4, titles: titles)
        sleep(1)
        if verify() { return }
        // Retry: title lookup anywhere (floating bar), then coordinate again.
        for t in titles {
            let b = app.buttons[t].firstMatch
            if b.exists {
                let f = b.frame
                let wf = app.windows.firstMatch.frame
                app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))
                    .withOffset(CGVector(dx: f.midX - wf.minX, dy: f.midY - wf.minY)).tap()
                sleep(1)
                if verify() { return }
            }
        }
        tapTab(app, index: index, count: 4, titles: titles)
        sleep(1)
    }

    func testCaptureScreenshots() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting", "--sample-data"]
        app.launch()
        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 20))
        sleep(2)

        // 1. Rate cards (Nepali default)
        saveScreenshot(named: "01_rate_cards")

        // 2. Rate detail with city comparison
        let row = app.buttons["rate_row_pl_concealed"].firstMatch
        if row.waitForExistence(timeout: 5) {
            row.tap()
        } else {
            let any = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'rate_row_'")).firstMatch
            if any.exists { any.tap() }
        }
        sleep(1)
        saveScreenshot(named: "02_rate_detail")
        let back = app.navigationBars.buttons.element(boundBy: 0)
        if back.exists && back.isHittable { back.tap() }
        sleep(1)

        // 3. Estimate
        goToTab(app, index: 1, titles: ["अनुमान", "Estimate"]) { app.buttons["add_job"].firstMatch.exists }
        let add = app.buttons["add_job"].firstMatch
        if add.waitForExistence(timeout: 3) {
            add.tap()
            sleep(1)
            for id in ["pl_tap_repair", "pl_flush", "el_fan_ceil"] {
                let r = app.buttons["rate_row_" + id].firstMatch
                if r.waitForExistence(timeout: 2) { r.tap(); usleep(300_000) }
            }
            let done = app.buttons.matching(NSPredicate(format: "label == %@ OR label == %@", "सकियो", "Done")).firstMatch
            if done.exists { done.tap() } else { app.swipeDown() }
            sleep(1)
        }
        saveScreenshot(named: "03_job_estimator")

        // 4. My trusted technicians
        goToTab(app, index: 2, titles: ["मेरो मिस्त्री", "My Mistri"]) { app.buttons["add_technician"].firstMatch.exists }
        saveScreenshot(named: "04_trusted_mistri_book")

        // 5. Emergency helplines
        goToTab(app, index: 3, titles: ["आपतकालीन", "Emergency"]) {
            app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "१००")).firstMatch.exists
        }
        saveScreenshot(named: "05_emergency_helplines")
    }
}
