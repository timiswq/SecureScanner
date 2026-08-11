import Foundation

struct TemporaryPDFExport: Sendable {
    nonisolated static let retentionInterval: TimeInterval = 24 * 60 * 60

    let fileURL: URL
    let displayName: String
    private let exportDirectoryURL: URL

    nonisolated static func create(
        pdfData: Data,
        documentName: String,
        fileManager: FileManager = .default,
        temporaryDirectory: URL = FileManager.default.temporaryDirectory,
        identifier: UUID = UUID(),
        now: Date = .now
    ) throws -> TemporaryPDFExport {
        try? cleanupStaleExports(
            fileManager: fileManager,
            temporaryDirectory: temporaryDirectory,
            olderThan: now.addingTimeInterval(-retentionInterval)
        )

        let exportsDirectory = exportsDirectory(in: temporaryDirectory)
        try fileManager.createDirectory(
            at: exportsDirectory,
            withIntermediateDirectories: true,
            attributes: [.protectionKey: FileProtectionType.complete]
        )

        let identifierString = identifier.uuidString.lowercased()
        let exportDirectoryURL = exportsDirectory.appending(
            path: identifierString,
            directoryHint: .isDirectory
        )
        try fileManager.createDirectory(
            at: exportDirectoryURL,
            withIntermediateDirectories: false,
            attributes: [.protectionKey: FileProtectionType.complete]
        )
        let fileURL = exportDirectoryURL.appending(path: storageFileName(for: identifier))

        do {
            try pdfData.write(
                to: fileURL,
                options: [.atomic, .completeFileProtection]
            )

            var resourceValues = URLResourceValues()
            resourceValues.isExcludedFromBackup = true
            var protectedFileURL = fileURL
            try protectedFileURL.setResourceValues(resourceValues)

            return TemporaryPDFExport(
                fileURL: fileURL,
                displayName: DocumentFileName.pdf(for: documentName),
                exportDirectoryURL: exportDirectoryURL
            )
        } catch {
            try? fileManager.removeItem(at: exportDirectoryURL)
            throw error
        }
    }

    nonisolated func cleanup(fileManager: FileManager = .default) throws {
        guard fileManager.fileExists(atPath: exportDirectoryURL.path) else {
            return
        }

        try fileManager.removeItem(at: exportDirectoryURL)
    }

    nonisolated static func cleanupStaleExports(
        fileManager: FileManager = .default,
        temporaryDirectory: URL = FileManager.default.temporaryDirectory,
        olderThan cutoff: Date
    ) throws {
        let exportsDirectory = exportsDirectory(in: temporaryDirectory)
        guard fileManager.fileExists(atPath: exportsDirectory.path) else {
            return
        }

        let exportURLs = try fileManager.contentsOfDirectory(
            at: exportsDirectory,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        )

        for exportDirectoryURL in exportURLs {
            let directoryValues = try exportDirectoryURL.resourceValues(
                forKeys: [.contentModificationDateKey, .isDirectoryKey]
            )
            guard directoryValues.isDirectory == true,
                  let identifier = UUID(uuidString: exportDirectoryURL.lastPathComponent) else {
                continue
            }

            let exportURL = exportDirectoryURL.appending(path: storageFileName(for: identifier))
            let exportValues = try? exportURL.resourceValues(
                forKeys: [.contentModificationDateKey, .isRegularFileKey]
            )
            let modificationDate = exportValues?.isRegularFile == true
                ? exportValues?.contentModificationDate
                : directoryValues.contentModificationDate
            guard let modificationDate,
                  modificationDate < cutoff else {
                continue
            }

            try fileManager.removeItem(at: exportDirectoryURL)
        }
    }

    nonisolated static func cleanupStaleExportsBestEffort(
        fileManager: FileManager = .default,
        temporaryDirectory: URL = FileManager.default.temporaryDirectory,
        now: Date = .now
    ) {
        // A process can terminate before UIActivityViewController reports completion.
        // This is opportunistic cleanup, not a secure-deletion guarantee.
        try? cleanupStaleExports(
            fileManager: fileManager,
            temporaryDirectory: temporaryDirectory,
            olderThan: now.addingTimeInterval(-retentionInterval)
        )
    }

    nonisolated private static func exportsDirectory(in temporaryDirectory: URL) -> URL {
        temporaryDirectory.appending(path: "SecureScannerPDFExports", directoryHint: .isDirectory)
    }

    nonisolated private static func storageFileName(for identifier: UUID) -> String {
        "SecureScanner-\(identifier.uuidString.lowercased()).pdf"
    }
}
