import XCTest

final class VehicleDashboardUITests: XCTestCase {
    @MainActor
    func testListToDetailsAndRefresh() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()

        let row = app.descendants(matching: .any)["vehicleRow_1"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 20))
        attach(app, name: "1-vehicle-list")
        row.tap()

        let refresh = app.buttons["refreshButton"]
        XCTAssertTrue(refresh.waitForExistence(timeout: 10))
        XCTAssertTrue(app.navigationBars["Simple One"].exists)
        attach(app, name: "2-vehicle-details")
        refresh.tap()

        XCTAssertTrue(refresh.waitForExistence(timeout: 10))
        attach(app, name: "3-after-refresh")
    }

    @MainActor
    private func attach(_ app: XCUIApplication, name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
