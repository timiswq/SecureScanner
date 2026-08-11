import XCTest
@testable import SecureScanner

final class CGSizeExtensionsTests: XCTestCase {
    func testAspectFitConstrainsLandscapeSizeByWidth() {
        let result = CGSize(width: 200, height: 100).aspectFit(CGSize(width: 100, height: 100))

        XCTAssertEqual(result.width, 100, accuracy: 0.001)
        XCTAssertEqual(result.height, 50, accuracy: 0.001)
    }

    func testAspectFitConstrainsPortraitSizeByHeight() {
        let result = CGSize(width: 50, height: 100).aspectFit(CGSize(width: 200, height: 100))

        XCTAssertEqual(result.width, 50, accuracy: 0.001)
        XCTAssertEqual(result.height, 100, accuracy: 0.001)
    }
}
