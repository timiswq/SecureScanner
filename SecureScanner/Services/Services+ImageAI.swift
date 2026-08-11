//
//  Services+ImageAI.swift
//  MarkOnce_SwiftUI
//
//  Created by Qing Wang on 2025/3/6.
//  Copyright © 2025 Tim. All rights reserved.
//

import Vision
import SwiftUI
import NaturalLanguage

actor ImageAI{
    func ocrImage(image: UIImage) async throws -> String{
        var content = ""
        guard let imageData = image.pngData() else{
            let message = "图像数据为空，无法分析"
            print("马克报错:\(message)")
            throw NSError(domain: message, code: 10000)
        }
        var recognizer = RecognizeTextRequest()
        recognizer.automaticallyDetectsLanguage = true
        recognizer.recognitionLevel = .accurate
        let res = try await recognizer.perform(on: imageData)

        let candidates = res.compactMap { observation -> OCRTitleCandidate? in
            guard let topCandidate = observation.topCandidates(1).first else {
                return nil
            }

            return OCRTitleCandidate(
                text: topCandidate.string,
                confidence: topCandidate.confidence,
                width: observation.boundingBox.width,
                height: observation.boundingBox.height
            )
        }
        let preferredText = OCRTitleSelector.preferredText(in: candidates)
        if !preferredText.isEmpty {
            content = strippingNonContentCharacters(str: preferredText)
        }

        return content
    }
    /// 去除所有非内容字符（保留字母、数字、中日韩文字及常用符号）
    private func strippingNonContentCharacters(str: String) -> String{
        let tagger = NLTagger(tagSchemes: [.nameType])
        var words: [String] = []
        tagger.string = str
        let options: NLTagger.Options = [.omitWhitespace, .omitPunctuation, .joinNames]
        tagger.enumerateTags(in: str.startIndex..<str.endIndex,
                             unit: .word,
                             scheme: .nameType,
                             options: options)
        { tag, tokenRange in
            if tag != nil {
                let txt = String(str[tokenRange])
                words.append(txt)
            }
            return true
        }
                         
        return words.joined()
    }
}
