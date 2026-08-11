import SwiftData
import XCTest
@testable import SecureScanner

@MainActor
final class DocumentModelTests: XCTestCase {
    func testDocumentPersistsMetadataAndSyntheticPages() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let document = Document(name: "Synthetic Scan")
        let firstPage = DocumentPage(document: document, pageIndex: 0, pageData: Data([0x01, 0x02]))
        let secondPage = DocumentPage(document: document, pageIndex: 1, pageData: Data([0x03]))
        document.pages = [secondPage, firstPage]

        context.insert(document)
        try context.save()

        let documents = try context.fetch(FetchDescriptor<Document>())
        let persisted = try XCTUnwrap(documents.first)
        let pages = try XCTUnwrap(persisted.pages).sorted { $0.pageIndex < $1.pageIndex }

        XCTAssertEqual(documents.count, 1)
        XCTAssertEqual(persisted.name, "Synthetic Scan")
        XCTAssertFalse(persisted.isLocked)
        XCTAssertEqual(pages.map(\.pageIndex), [0, 1])
        XCTAssertEqual(pages.map(\.pageData), [Data([0x01, 0x02]), Data([0x03])])
    }

    func testDeletingDocumentCascadesToPages() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let document = Document(name: "Synthetic Scan")
        let page = DocumentPage(document: document, pageIndex: 0, pageData: Data([0x0A]))
        document.pages = [page]

        context.insert(document)
        try context.save()
        context.delete(document)
        try context.save()

        let documents = try context.fetch(FetchDescriptor<Document>())
        let pages = try context.fetch(FetchDescriptor<DocumentPage>())

        XCTAssertTrue(documents.isEmpty)
        XCTAssertTrue(pages.isEmpty)
    }

    private func makeContainer() throws -> ModelContainer {
        let schema = Schema([Document.self, DocumentPage.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
