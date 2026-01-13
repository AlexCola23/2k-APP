import Foundation
import SwiftData

@Model
final class Friend {
    var id: UUID
    var name: String
    var username: String
    var dateAdded: Date

    // Shared stats - In a real app, this would sync from a backend
    var sharedGames: [SharedGame]

    init(
        id: UUID = UUID(),
        name: String = "",
        username: String = "",
        dateAdded: Date = Date(),
        sharedGames: [SharedGame] = []
    ) {
        self.id = id
        self.name = name
        self.username = username
        self.dateAdded = dateAdded
        self.sharedGames = sharedGames
    }
}

// Codable version of Game for sharing/syncing
struct SharedGame: Codable, Hashable {
    let id: UUID
    let date: Date
    let playerName: String
    let points: Int
    let rebounds: Int
    let assists: Int
    let steals: Int
    let blocks: Int
    let fieldGoalsMade: Int
    let fieldGoalsAttempted: Int
    let threePointersMade: Int
    let threePointersAttempted: Int
    let isWin: Bool

    var fieldGoalPercentage: Double {
        guard fieldGoalsAttempted > 0 else { return 0 }
        return Double(fieldGoalsMade) / Double(fieldGoalsAttempted) * 100
    }

    var threePointPercentage: Double {
        guard threePointersAttempted > 0 else { return 0 }
        return Double(threePointersMade) / Double(threePointersAttempted) * 100
    }

    static func from(game: Game) -> SharedGame {
        SharedGame(
            id: game.id,
            date: game.date,
            playerName: game.playerName,
            points: game.points,
            rebounds: game.rebounds,
            assists: game.assists,
            steals: game.steals,
            blocks: game.blocks,
            fieldGoalsMade: game.fieldGoalsMade,
            fieldGoalsAttempted: game.fieldGoalsAttempted,
            threePointersMade: game.threePointersMade,
            threePointersAttempted: game.threePointersAttempted,
            isWin: game.isWin
        )
    }
}
