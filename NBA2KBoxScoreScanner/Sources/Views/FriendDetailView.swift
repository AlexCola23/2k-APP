import SwiftUI
import SwiftData

struct FriendDetailView: View {
    let friend: Friend
    let myGames: [Game]

    @Environment(\.modelContext) private var modelContext

    private var friendStats: CareerStats {
        let games = friend.sharedGames.map { sharedGame -> Game in
            Game(
                id: sharedGame.id,
                date: sharedGame.date,
                playerName: sharedGame.playerName,
                points: sharedGame.points,
                rebounds: sharedGame.rebounds,
                assists: sharedGame.assists,
                steals: sharedGame.steals,
                blocks: sharedGame.blocks,
                fieldGoalsMade: sharedGame.fieldGoalsMade,
                fieldGoalsAttempted: sharedGame.fieldGoalsAttempted,
                threePointersMade: sharedGame.threePointersMade,
                threePointersAttempted: sharedGame.threePointersAttempted,
                isWin: sharedGame.isWin
            )
        }
        return CareerStats.from(games: games)
    }

    private var myStats: CareerStats {
        CareerStats.from(games: myGames)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Friend Header
                VStack(spacing: 10) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)

                    Text(friend.name)
                        .font(.title)
                        .bold()

                    Text("@\(friend.username)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    HStack(spacing: 30) {
                        VStack {
                            Text("\(friendStats.totalGames)")
                                .font(.title2)
                                .bold()
                            Text("Games")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        VStack {
                            Text("\(friendStats.wins)-\(friendStats.losses)")
                                .font(.title2)
                                .bold()
                            Text("Record")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.ultraThinMaterial)
                .cornerRadius(15)

                // Stats Comparison
                VStack(alignment: .leading, spacing: 15) {
                    Text("Stats Comparison")
                        .font(.title2)
                        .bold()

                    ComparisonRow(
                        label: "Points",
                        yourValue: myStats.averagePoints,
                        theirValue: friendStats.averagePoints,
                        format: "%.1f"
                    )

                    ComparisonRow(
                        label: "Rebounds",
                        yourValue: myStats.averageRebounds,
                        theirValue: friendStats.averageRebounds,
                        format: "%.1f"
                    )

                    ComparisonRow(
                        label: "Assists",
                        yourValue: myStats.averageAssists,
                        theirValue: friendStats.averageAssists,
                        format: "%.1f"
                    )

                    ComparisonRow(
                        label: "Steals",
                        yourValue: myStats.averageSteals,
                        theirValue: friendStats.averageSteals,
                        format: "%.1f"
                    )

                    ComparisonRow(
                        label: "Blocks",
                        yourValue: myStats.averageBlocks,
                        theirValue: friendStats.averageBlocks,
                        format: "%.1f"
                    )

                    ComparisonRow(
                        label: "FG%",
                        yourValue: myStats.averageFGPercentage,
                        theirValue: friendStats.averageFGPercentage,
                        format: "%.1f%%"
                    )

                    ComparisonRow(
                        label: "3P%",
                        yourValue: myStats.average3PPercentage,
                        theirValue: friendStats.average3PPercentage,
                        format: "%.1f%%"
                    )

                    ComparisonRow(
                        label: "Win %",
                        yourValue: myStats.winPercentage,
                        theirValue: friendStats.winPercentage,
                        format: "%.1f%%"
                    )
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(15)

                // Recent Games
                VStack(alignment: .leading, spacing: 10) {
                    Text("Recent Games")
                        .font(.title2)
                        .bold()

                    ForEach(friend.sharedGames.prefix(5).sorted(by: { $0.date > $1.date }), id: \.id) { game in
                        SharedGameRowView(game: game)
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(15)
            }
            .padding()
        }
        .navigationTitle(friend.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ComparisonRow: View {
    let label: String
    let yourValue: Double
    let theirValue: Double
    let format: String

    private var isYouWinning: Bool {
        yourValue > theirValue
    }

    private var isTied: Bool {
        abs(yourValue - theirValue) < 0.1
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text(label)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
            }

            HStack(spacing: 20) {
                // You
                VStack(alignment: .leading, spacing: 4) {
                    Text("You")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(String(format: format, yourValue))
                        .font(.headline)
                        .foregroundColor(isYouWinning && !isTied ? .green : .primary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if !isTied {
                    Image(systemName: isYouWinning ? "chevron.right" : "chevron.left")
                        .foregroundColor(isYouWinning ? .green : .red)
                } else {
                    Image(systemName: "equal")
                        .foregroundColor(.secondary)
                }

                // Them
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Them")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(String(format: format, theirValue))
                        .font(.headline)
                        .foregroundColor(!isYouWinning && !isTied ? .green : .primary)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }

            Divider()
        }
    }
}

struct SharedGameRowView: View {
    let game: SharedGame

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(game.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)

                HStack(spacing: 15) {
                    Label("\(game.points)", systemImage: "basketball.fill")
                        .font(.caption)
                    Label("\(game.rebounds)", systemImage: "arrow.down.circle.fill")
                        .font(.caption)
                    Label("\(game.assists)", systemImage: "person.2.fill")
                        .font(.caption)
                }
                .foregroundColor(.secondary)
            }

            Spacer()

            Text(game.isWin ? "W" : "L")
                .font(.caption)
                .bold()
                .foregroundColor(.white)
                .frame(width: 30, height: 30)
                .background(game.isWin ? Color.green : Color.red)
                .clipShape(Circle())
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(10)
    }
}
