import XCTest
@testable import SecureScanner

final class DocumentFileNameTests: XCTestCase {
    func testPDFNameReplacesPathSeparators() {
        XCTAssertEqual(
            DocumentFileName.pdf(for: "Quarterly / Scan/01"),
            "Quarterly _ Scan_01.pdf"
        )
    }

    func testPDFNamePreservesUnicodeTitle() {
        XCTAssertEqual(DocumentFileName.pdf(for: "示例扫描件"), "示例扫描件.pdf")
    }
}
