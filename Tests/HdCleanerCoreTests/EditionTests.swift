import XCTest
@testable import HdCleanerCore

final class EditionTests: XCTestCase {
    func testDevelopmentEditionKeepsItsDataApart() {
        XCTAssertTrue(Edition.isDevelopment("com.stephan.hdcleaner.dev"))
        XCTAssertFalse(Edition.isDevelopment("com.stephan.hdcleaner"))
        XCTAssertFalse(Edition.isDevelopment(nil))
        XCTAssertEqual(Edition.folder(dev: false), "hdCLEANER")
        XCTAssertNotEqual(Edition.folder(dev: true), Edition.folder(dev: false))
    }
}
