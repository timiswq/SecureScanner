import XCTest
@testable import SecureScanner

final class TemporaryPDFExportTests: XCTestCase {
    private let fileManager = FileManager.default
    private var sandboxURL: URL!

    override func setUpWithError() throws {
        sandboxURL = fileManager.temporaryDirectory
            .appending(path: "TemporaryPDFExportTests-\(UUID().uuidString)", directoryHint: .isDirectory)
        try fileManager.createDirectory(at: sandboxURL, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        if fileManager.fileExists(atPath: sandboxURL.path) {
            try fileManager.removeItem(at: sandboxURL)
        }
        sandboxURL = nil
    }

    func testCreateKeepsUnicodeDisplayNameOutOfOpaqueStoragePath() throws {
        let identifier = try XCTUnwrap(UUID(uuidString: "00000000-0000-0000-0000-0000000000A1"))
        let bytes = Data([0x25, 0x50, 0x44, 0x46, 0x2D, 0x31])

        let export = try TemporaryPDFExport.create(
            pdfData: bytes,
            documentName: "示例/扫描件",
            fileManager: fileManager,
            temporaryDirectory: sandboxURL,
            identifier: identifier
        )

        XCTAssertEqual(export.displayName, "示例_扫描件.pdf")
        XCTAssertEqual(
            export.fileURL.lastPathComponent,
            "SecureScanner-00000000-0000-0000-0000-0000000000a1.pdf"
        )
        XCTAssertEqual(
            export.fileURL.deletingLastPathComponent().deletingLastPathComponent().lastPathComponent,
            "SecureScannerPDFExports"
        )
        XCTAssertFalse(export.fileURL.path.contains("示例"))
        XCTAssertFalse(export.fileURL.path.contains("扫描件"))
        XCTAssertEqual(try Data(contentsOf: export.fileURL), bytes)
    }

    func testRepeatedExportsUseIndependentFilesWithoutOverwritingEarlierBytes() throws {
        let firstIdentifier = try XCTUnwrap(UUID(uuidString: "00000000-0000-0000-0000-0000000000B1"))
        let secondIdentifier = try XCTUnwrap(UUID(uuidString: "00000000-0000-0000-0000-0000000000B2"))
        let firstBytes = Data([0x01, 0x02, 0x03])
        let secondBytes = Data([0x04, 0x05, 0x06])

        let firstExport = try TemporaryPDFExport.create(
            pdfData: firstBytes,
            documentName: "Repeated Export",
            fileManager: fileManager,
            temporaryDirectory: sandboxURL,
            identifier: firstIdentifier
        )
        let secondExport = try TemporaryPDFExport.create(
            pdfData: secondBytes,
            documentName: "Repeated Export",
            fileManager: fileManager,
            temporaryDirectory: sandboxURL,
            identifier: secondIdentifier
        )

        XCTAssertNotEqual(firstExport.fileURL, secondExport.fileURL)
        XCTAssertEqual(try Data(contentsOf: firstExport.fileURL), firstBytes)
        XCTAssertEqual(try Data(contentsOf: secondExport.fileURL), secondBytes)
    }

    func testCreateRefusesToOverwriteAnExistingIdentifierPath() throws {
        let identifier = try XCTUnwrap(UUID(uuidString: "00000000-0000-0000-0000-0000000000B3"))
        let firstBytes = Data([0x07, 0x08, 0x09])
        let firstExport = try TemporaryPDFExport.create(
            pdfData: firstBytes,
            documentName: "First Title",
            fileManager: fileManager,
            temporaryDirectory: sandboxURL,
            identifier: identifier
        )

        XCTAssertThrowsError(
            try TemporaryPDFExport.create(
                pdfData: Data([0x0A]),
                documentName: "Second Title",
                fileManager: fileManager,
                temporaryDirectory: sandboxURL,
                identifier: identifier
            )
        )
        XCTAssertEqual(try Data(contentsOf: firstExport.fileURL), firstBytes)
    }

    func testCleanupRemovesOnlyItsExportAndIsIdempotent() throws {
        let firstIdentifier = try XCTUnwrap(UUID(uuidString: "00000000-0000-0000-0000-0000000000C1"))
        let secondIdentifier = try XCTUnwrap(UUID(uuidString: "00000000-0000-0000-0000-0000000000C2"))
        let firstExport = try TemporaryPDFExport.create(
            pdfData: Data([0x10]),
            documentName: "First",
            fileManager: fileManager,
            temporaryDirectory: sandboxURL,
            identifier: firstIdentifier
        )
        let secondExport = try TemporaryPDFExport.create(
            pdfData: Data([0x20]),
            documentName: "Second",
            fileManager: fileManager,
            temporaryDirectory: sandboxURL,
            identifier: secondIdentifier
        )

        try firstExport.cleanup(fileManager: fileManager)
        try firstExport.cleanup(fileManager: fileManager)

        XCTAssertFalse(fileManager.fileExists(atPath: firstExport.fileURL.path))
        XCTAssertTrue(fileManager.fileExists(atPath: secondExport.fileURL.path))
    }

    func testStaleCleanupRemovesOnlyOldHelperOwnedExports() throws {
        let oldIdentifier = try XCTUnwrap(UUID(uuidString: "00000000-0000-0000-0000-0000000000D1"))
        let freshIdentifier = try XCTUnwrap(UUID(uuidString: "00000000-0000-0000-0000-0000000000D2"))
        let oldExport = try TemporaryPDFExport.create(
            pdfData: Data([0x30]),
            documentName: "Old",
            fileManager: fileManager,
            temporaryDirectory: sandboxURL,
            identifier: oldIdentifier
        )
        let freshExport = try TemporaryPDFExport.create(
            pdfData: Data([0x40]),
            documentName: "Fresh",
            fileManager: fileManager,
            temporaryDirectory: sandboxURL,
            identifier: freshIdentifier
        )
        let unrelatedURL = oldExport.fileURL
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appending(path: "keep.txt")
        try Data([0x50]).write(to: unrelatedURL)

        let cutoff = Date(timeIntervalSince1970: 2_000_000)
        try fileManager.setAttributes(
            [.modificationDate: cutoff.addingTimeInterval(-1)],
            ofItemAtPath: oldExport.fileURL.path
        )
        try fileManager.setAttributes(
            [.modificationDate: cutoff],
            ofItemAtPath: freshExport.fileURL.path
        )
        try fileManager.setAttributes(
            [.modificationDate: cutoff.addingTimeInterval(-1)],
            ofItemAtPath: unrelatedURL.path
        )

        try TemporaryPDFExport.cleanupStaleExports(
            fileManager: fileManager,
            temporaryDirectory: sandboxURL,
            olderThan: cutoff
        )

        XCTAssertFalse(fileManager.fileExists(atPath: oldExport.fileURL.path))
        XCTAssertTrue(fileManager.fileExists(atPath: freshExport.fileURL.path))
        XCTAssertTrue(fileManager.fileExists(atPath: unrelatedURL.path))
    }

    func testStaleCleanupRemovesAnOldEmptyDirectoryFromInterruptedCreation() throws {
        let exportsDirectory = sandboxURL.appending(
            path: "SecureScannerPDFExports",
            directoryHint: .isDirectory
        )
        let interruptedDirectory = exportsDirectory.appending(
            path: "00000000-0000-0000-0000-0000000000e1",
            directoryHint: .isDirectory
        )
        try fileManager.createDirectory(at: interruptedDirectory, withIntermediateDirectories: true)

        let cutoff = Date(timeIntervalSince1970: 3_000_000)
        try fileManager.setAttributes(
            [.modificationDate: cutoff.addingTimeInterval(-1)],
            ofItemAtPath: interruptedDirectory.path
        )

        try TemporaryPDFExport.cleanupStaleExports(
            fileManager: fileManager,
            temporaryDirectory: sandboxURL,
            olderThan: cutoff
        )

        XCTAssertFalse(fileManager.fileExists(atPath: interruptedDirectory.path))
    }
}
