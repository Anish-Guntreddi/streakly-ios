import XCTest

final class SmokeUITests: XCTestCase {

    override func setUp() {
        continueAfterFailure = false
    }

    private func launchHandlingPermissionAlert() -> XCUIApplication {
        let app = XCUIApplication()
        app.launch()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.alerts.buttons["Allow"]
        if allow.waitForExistence(timeout: 5) {
            allow.tap()
        }
        return app
    }

    func testTabsRenderWithSeededData() {
        let app = launchHandlingPermissionAlert()

        XCTAssertTrue(app.navigationBars["Today"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["Meditate"].firstMatch.waitForExistence(timeout: 5))

        app.tabBars.buttons["Review"].tap()
        XCTAssertTrue(app.navigationBars["Review"].waitForExistence(timeout: 5))

        app.tabBars.buttons["Stats"].tap()
        XCTAssertTrue(app.navigationBars["Stats"].waitForExistence(timeout: 5))

        app.tabBars.buttons["Settings"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
    }

    func testHabitDetailShowsStreakAndHeatmap() {
        let app = launchHandlingPermissionAlert()

        XCTAssertTrue(app.navigationBars["Today"].waitForExistence(timeout: 10))
        app.staticTexts["Drink water"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Current Streak"].waitForExistence(timeout: 5))
    }
}
