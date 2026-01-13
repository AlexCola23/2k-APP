import Foundation
import Vision
import UIKit

class BoxScoreOCRService: ObservableObject {
    @Published var recognizedText: String = ""
    @Published var isProcessing: Bool = false
    @Published var parsedStats: Game?

    func recognizeText(from image: UIImage, completion: @escaping (Game?) -> Void) {
        guard let cgImage = image.cgImage else {
            completion(nil)
            return
        }

        isProcessing = true

        let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        let request = VNRecognizeTextRequest { [weak self] request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation],
                  error == nil else {
                DispatchQueue.main.async {
                    self?.isProcessing = false
                    completion(nil)
                }
                return
            }

            let recognizedStrings = observations.compactMap { observation in
                observation.topCandidates(1).first?.string
            }

            let fullText = recognizedStrings.joined(separator: "\n")

            DispatchQueue.main.async {
                self?.recognizedText = fullText
                let game = self?.parseBoxScore(from: fullText)
                self?.parsedStats = game
                self?.isProcessing = false
                completion(game)
            }
        }

        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true

        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try requestHandler.perform([request])
            } catch {
                DispatchQueue.main.async {
                    self.isProcessing = false
                    completion(nil)
                }
            }
        }
    }

    private func parseBoxScore(from text: String) -> Game {
        let lines = text.components(separatedBy: .newlines)
        var game = Game()

        // Extract player name (usually at the top or in a header)
        if let nameLine = lines.first(where: { $0.count > 3 && !$0.allSatisfy({ $0.isNumber }) }) {
            game.playerName = nameLine.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // Parse stats using pattern matching
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)

            // Points
            if trimmed.contains("PTS") || trimmed.contains("Points") {
                if let value = extractNumber(from: trimmed) {
                    game.points = value
                }
            }

            // Rebounds
            if trimmed.contains("REB") || trimmed.contains("Rebounds") {
                if let value = extractNumber(from: trimmed) {
                    game.rebounds = value
                }
            }

            // Assists
            if trimmed.contains("AST") || trimmed.contains("Assists") {
                if let value = extractNumber(from: trimmed) {
                    game.assists = value
                }
            }

            // Steals
            if trimmed.contains("STL") || trimmed.contains("Steals") {
                if let value = extractNumber(from: trimmed) {
                    game.steals = value
                }
            }

            // Blocks
            if trimmed.contains("BLK") || trimmed.contains("Blocks") {
                if let value = extractNumber(from: trimmed) {
                    game.blocks = value
                }
            }

            // Field Goals (FG)
            if trimmed.contains("FG") && !trimmed.contains("3P") && !trimmed.contains("FT") {
                let numbers = extractFraction(from: trimmed)
                game.fieldGoalsMade = numbers.made
                game.fieldGoalsAttempted = numbers.attempted
            }

            // Three Pointers (3P)
            if trimmed.contains("3P") {
                let numbers = extractFraction(from: trimmed)
                game.threePointersMade = numbers.made
                game.threePointersAttempted = numbers.attempted
            }

            // Free Throws (FT)
            if trimmed.contains("FT") {
                let numbers = extractFraction(from: trimmed)
                game.freeThrowsMade = numbers.made
                game.freeThrowsAttempted = numbers.attempted
            }

            // Turnovers
            if trimmed.contains("TO") || trimmed.contains("Turnovers") {
                if let value = extractNumber(from: trimmed) {
                    game.turnovers = value
                }
            }

            // Fouls
            if trimmed.contains("PF") || trimmed.contains("Fouls") {
                if let value = extractNumber(from: trimmed) {
                    game.fouls = value
                }
            }

            // Minutes
            if trimmed.contains("MIN") || trimmed.contains("Minutes") {
                if let value = extractNumber(from: trimmed) {
                    game.minutes = value
                }
            }
        }

        return game
    }

    private func extractNumber(from text: String) -> Int? {
        let pattern = "\\d+"
        if let regex = try? NSRegularExpression(pattern: pattern),
           let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
           let range = Range(match.range, in: text) {
            return Int(text[range])
        }
        return nil
    }

    private func extractFraction(from text: String) -> (made: Int, attempted: Int) {
        // Pattern: "10/15" or "10-15"
        let pattern = "(\\d+)[/-](\\d+)"
        if let regex = try? NSRegularExpression(pattern: pattern),
           let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) {

            if let madeRange = Range(match.range(at: 1), in: text),
               let attemptedRange = Range(match.range(at: 2), in: text),
               let made = Int(text[madeRange]),
               let attempted = Int(text[attemptedRange]) {
                return (made, attempted)
            }
        }
        return (0, 0)
    }
}
