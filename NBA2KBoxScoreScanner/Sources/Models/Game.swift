import Foundation
import SwiftData

@Model
final class Game {
    var id: UUID
    var date: Date
    var teamName: String
    var opponentTeam: String

    // Player Stats
    var playerName: String
    var points: Int
    var rebounds: Int
    var assists: Int
    var steals: Int
    var blocks: Int
    var fieldGoalsMade: Int
    var fieldGoalsAttempted: Int
    var threePointersMade: Int
    var threePointersAttempted: Int
    var freeThrowsMade: Int
    var freeThrowsAttempted: Int
    var turnovers: Int
    var fouls: Int
    var minutes: Int

    // Game Result
    var teamScore: Int
    var opponentScore: Int
    var isWin: Bool

    // Computed Properties
    var fieldGoalPercentage: Double {
        guard fieldGoalsAttempted > 0 else { return 0 }
        return Double(fieldGoalsMade) / Double(fieldGoalsAttempted) * 100
    }

    var threePointPercentage: Double {
        guard threePointersAttempted > 0 else { return 0 }
        return Double(threePointersMade) / Double(threePointersAttempted) * 100
    }

    var freeThrowPercentage: Double {
        guard freeThrowsAttempted > 0 else { return 0 }
        return Double(freeThrowsMade) / Double(freeThrowsAttempted) * 100
    }

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        teamName: String = "",
        opponentTeam: String = "",
        playerName: String = "",
        points: Int = 0,
        rebounds: Int = 0,
        assists: Int = 0,
        steals: Int = 0,
        blocks: Int = 0,
        fieldGoalsMade: Int = 0,
        fieldGoalsAttempted: Int = 0,
        threePointersMade: Int = 0,
        threePointersAttempted: Int = 0,
        freeThrowsMade: Int = 0,
        freeThrowsAttempted: Int = 0,
        turnovers: Int = 0,
        fouls: Int = 0,
        minutes: Int = 0,
        teamScore: Int = 0,
        opponentScore: Int = 0,
        isWin: Bool = false
    ) {
        self.id = id
        self.date = date
        self.teamName = teamName
        self.opponentTeam = opponentTeam
        self.playerName = playerName
        self.points = points
        self.rebounds = rebounds
        self.assists = assists
        self.steals = steals
        self.blocks = blocks
        self.fieldGoalsMade = fieldGoalsMade
        self.fieldGoalsAttempted = fieldGoalsAttempted
        self.threePointersMade = threePointersMade
        self.threePointersAttempted = threePointersAttempted
        self.freeThrowsMade = freeThrowsMade
        self.freeThrowsAttempted = freeThrowsAttempted
        self.turnovers = turnovers
        self.fouls = fouls
        self.minutes = minutes
        self.teamScore = teamScore
        self.opponentScore = opponentScore
        self.isWin = isWin
    }
}

// Career Stats Calculator
struct CareerStats {
    let totalGames: Int
    let wins: Int
    let losses: Int
    let averagePoints: Double
    let averageRebounds: Double
    let averageAssists: Double
    let averageSteals: Double
    let averageBlocks: Double
    let averageFGPercentage: Double
    let average3PPercentage: Double
    let averageFTPercentage: Double
    let totalPoints: Int
    let totalRebounds: Int
    let totalAssists: Int

    var winPercentage: Double {
        guard totalGames > 0 else { return 0 }
        return Double(wins) / Double(totalGames) * 100
    }

    static func from(games: [Game]) -> CareerStats {
        guard !games.isEmpty else {
            return CareerStats(
                totalGames: 0,
                wins: 0,
                losses: 0,
                averagePoints: 0,
                averageRebounds: 0,
                averageAssists: 0,
                averageSteals: 0,
                averageBlocks: 0,
                averageFGPercentage: 0,
                average3PPercentage: 0,
                averageFTPercentage: 0,
                totalPoints: 0,
                totalRebounds: 0,
                totalAssists: 0
            )
        }

        let totalGames = games.count
        let wins = games.filter { $0.isWin }.count
        let losses = totalGames - wins

        let totalPoints = games.reduce(0) { $0 + $1.points }
        let totalRebounds = games.reduce(0) { $0 + $1.rebounds }
        let totalAssists = games.reduce(0) { $0 + $1.assists }
        let totalSteals = games.reduce(0) { $0 + $1.steals }
        let totalBlocks = games.reduce(0) { $0 + $1.blocks }

        let avgFG = games.map { $0.fieldGoalPercentage }.reduce(0, +) / Double(totalGames)
        let avg3P = games.map { $0.threePointPercentage }.reduce(0, +) / Double(totalGames)
        let avgFT = games.map { $0.freeThrowPercentage }.reduce(0, +) / Double(totalGames)

        return CareerStats(
            totalGames: totalGames,
            wins: wins,
            losses: losses,
            averagePoints: Double(totalPoints) / Double(totalGames),
            averageRebounds: Double(totalRebounds) / Double(totalGames),
            averageAssists: Double(totalAssists) / Double(totalGames),
            averageSteals: Double(totalSteals) / Double(totalGames),
            averageBlocks: Double(totalBlocks) / Double(totalGames),
            averageFGPercentage: avgFG,
            average3PPercentage: avg3P,
            averageFTPercentage: avgFT,
            totalPoints: totalPoints,
            totalRebounds: totalRebounds,
            totalAssists: totalAssists
        )
    }
}
