import XCTest
@testable import HdCleanerCore

final class FontReleaseTests: XCTestCase {
    func testActiveFontsUnderRemovedItem() {
        let paths = ["/Users/test/lib/a.otf", "/Users/test/lib/sub/b.ttf", "/Users/test/library/c.ttf", "/System/Library/Fonts/Helvetica.ttc"]
        XCTAssertEqual(FontRelease.active(under: URL(fileURLWithPath: "/Users/test/lib"), paths: paths).map(\.lastPathComponent), ["a.otf", "b.ttf"])
        XCTAssertEqual(FontRelease.active(under: URL(fileURLWithPath: "/Users/test/lib/a.otf"), paths: paths).count, 1)
        XCTAssertEqual(FontRelease.active(under: URL(fileURLWithPath: "/System/Library/Fonts"), paths: paths), [])
    }
}
