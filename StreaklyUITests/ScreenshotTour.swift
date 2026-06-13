import XCTest

final class ScreenshotTour: XCTestCase {

    override func setUp() {
        continueAfterFailure = false
    }

    private func snap(_ name: String, _ app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testTour() {
        let app = XCUIApplication()
        app.launch()

        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.alerts.buttons["Allow"]
        if allow.waitForExistence(timeout: 5) { allow.tap() }

        XCTAssertTrue(app.navigationBars["Today"].waitForExistence(timeout: 10))
        snap("01-today", app)

        app.staticTexts["Drink water"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Current Streak"].waitForExistence(timeout: 5))
        snap("02-habit-detail", app)
        app.navigationBars.buttons.element(boundBy: 0).tap()

        app.tabBars.buttons["Review"].tap()
        XCTAssertTrue(app.navigationBars["Review"].waitForExistence(timeout: 5))
        snap("03-review", app)

        app.tabBars.buttons["Stats"].tap()
        XCTAssertTrue(app.navigationBars["Stats"].waitForExistence(timeout: 5))
        snap("04-stats", app)
    }
}
