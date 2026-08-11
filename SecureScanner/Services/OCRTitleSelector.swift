import CoreGraphics

struct OCRTitleCandidate {
    let text: String
    let confidence: Float
    let width: CGFloat
    let height: CGFloat

    nonisolated var area: CGFloat {
        width * height
    }
}

enum OCRTitleSelector {
    nonisolated static func preferredText(in candidates: [OCRTitleCandidate]) -> String {
        var preferredText = ""
        var previousHeight: CGFloat = 0
        var previousArea: CGFloat = 0

        for candidate in candidates {
            if candidate.confidence > 0.2,
               (candidate.height / previousHeight) > 1.5,
               candidate.area > previousArea {
                preferredText = candidate.text
                previousHeight = candidate.height
                previousArea = candidate.area
            }
        }

        return preferredText
    }
}
