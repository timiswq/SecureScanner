import XCTest
@testable import SecureScanner

final class OCRTitleSelectorTests: XCTestCase {
    func testSelectsFirstEligibleCandidate() {
        let candidates = [
            OCRTitleCandidate(text: "Low confidence", confidence: 0.2, width: 0.9, height: 0.3),
            OCRTitleCandidate(text: "Primary", confidence: 0.9, width: 0.4, height: 0.1),
        ]

        XCTAssertEqual(OCRTitleSelector.preferredText(in: candidates), "Primary")
    }

    func testReplacesEarlierCandidateWhenLaterCandidateIsTallerAndLarger() {
        let candidates = [
            OCRTitleCandidate(text: "Small", confidence: 0.9, width: 0.5, height: 0.1),
            OCRTitleCandidate(text: "Large Heading", confidence: 0.9, width: 0.6, height: 0.16),
        ]

        XCTAssertEqual(OCRTitleSelector.preferredText(in: candidates), "Large Heading")
    }

    func testKeepsEarlierCandidateWhenHeightGrowthEqualsThreshold() {
        let candidates = [
            OCRTitleCandidate(text: "Original", confidence: 0.9, width: 4, height: 1),
            OCRTitleCandidate(text: "Exactly 1.5x", confidence: 0.9, width: 3, height: 1.5),
        ]

        XCTAssertEqual(OCRTitleSelector.preferredText(in: candidates), "Original")
    }

    func testKeepsEarlierCandidateWhenLaterCandidateIsTallerButSmaller() {
        let candidates = [
            OCRTitleCandidate(text: "Larger Area", confidence: 0.9, width: 4, height: 1),
            OCRTitleCandidate(text: "Taller Only", confidence: 0.9, width: 2, height: 1.6),
        ]

        XCTAssertEqual(OCRTitleSelector.preferredText(in: candidates), "Larger Area")
    }

    func testIgnoresThresholdConfidenceCandidateEvenWhenLarger() {
        let candidates = [
            OCRTitleCandidate(text: "Trusted", confidence: 0.9, width: 1, height: 1),
            OCRTitleCandidate(text: "Untrusted", confidence: 0.2, width: 2, height: 2),
        ]

        XCTAssertEqual(OCRTitleSelector.preferredText(in: candidates), "Trusted")
    }
}
