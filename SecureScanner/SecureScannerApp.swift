//
//  SecureScannerApp.swift
//  SecureScanner
//
//  Created by Qing Wang on 2025/10/31.
//

import SwiftUI
import SwiftData

@main
struct SecureScannerApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Document.self,
            DocumentPage.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .task {
                    await Task.detached(priority: .utility) {
                        TemporaryPDFExport.cleanupStaleExportsBestEffort()
                    }.value
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
