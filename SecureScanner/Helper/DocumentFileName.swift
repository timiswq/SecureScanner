import Foundation

enum DocumentFileName {
    nonisolated static func pdf(for documentName: String) -> String {
        "\(documentName).pdf".replacingOccurrences(of: "/", with: "_")
    }
}
