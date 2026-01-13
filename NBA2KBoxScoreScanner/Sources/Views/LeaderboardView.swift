import SwiftUI
import SwiftData

struct LeaderboardView: View {
    @Query private var friends: [Friend]
    @Query private var myGames: [Game]

    @State private var selectedCategory: LeaderboardCategory = .points
    @State private var sortedLeaders: [LeaderboardEntry] = []

    enum LeaderboardCategory: String, CaseIterable {
        case points = "Points"
        case rebounds = "Rebounds"
        case assists = "Assists"
        case steals = "Steals"
        case blocks = "Blocks"
        case fieldGoal = "FG%"
        case threePoint = "3P%"
        case wins = "Wins"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Category Picker
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(LeaderboardCategory.allCases, id: \.self) { category in
                            Button {
                                selectedCategory = category
                                updateLeaderboard()
                            } label: {
                                Text(category.rawValue)
                                    .font(.subheadline)
                                    .bold()
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedCategory == category ? Color.blue : Color.gray.opacity(0.2))
                                    .foregroundColor(selectedCategory == category ? .white : .primary)
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding()
                }
                .background(.ultraThinMaterial)

                // Leaderboard List
                if sortedLeaders.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "trophy")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("No Stats Available")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Add friends to see the leaderboard!")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(Array(sortedLeaders.enumerated()), id: \.element.id) { index, entry in
                                LeaderboardRowView(
                                    rank: index + 1,
                                    entry: entry,
                                    category: selectedCategory
                                )
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Leaderboard")
            .onAppear {
                updateLeaderboard()
            }
            .onChange(of: friends.count) { _, _ in
                updateLeaderboard()
            }
            .onChange(of: myGames.count) { _, _ in
                updateLeaderboard()
            }
        }
    }

    private func updateLeaderboard() {
        var entries: [LeaderboardEntry] = []

        // Add current user's stats
        let myStats = CareerStats.from(games: myGames)
        if !myGames.isEmpty {
            entries.append(LeaderboardEntry(
                id: UUID(),
                name: "You",
                stats: myStats,
                isCurrentUser: true
            ))
        }

        // Add friends' stats
        for friend in friends {
            if !friend.sharedGames.isEmpty {
                let friendGames = friend.sharedGames.map { sharedGame -> Game in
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
                let friendStats = CareerStats.from(games: friendGames)
                entries.append(LeaderboardEntry(
                    id: friend.id,
                    name: friend.name,
                    stats: friendStats,
                    isCurrentUser: false
                ))
            }
        }

        // Sort by selected category
        sortedLeaders = entries.sorted { entry1, entry2 in
            switch selectedCategory {
            case .points:
                return entry1.stats.averagePoints > entry2.stats.averagePoints
            case .rebounds:
                return entry1.stats.averageRebounds > entry2.stats.averageRebounds
            case .assists:
                return entry1.stats.averageAssists > entry2.stats.averageAssists
            case .steals:
                return entry1.stats.averageSteals > entry2.stats.averageSteals
            case .blocks:
                return entry1.stats.averageBlocks > entry2.stats.averageBlocks
            case .fieldGoal:
                return entry1.stats.averageFGPercentage > entry2.stats.averageFGPercentage
            case .threePoint:
                return entry1.stats.average3PPercentage > entry2.stats.average3PPercentage
            case .wins:
                return entry1.stats.wins > entry2.stats.wins
            }
        }
    }
}

struct LeaderboardEntry: Identifiable {
    let id: UUID
    let name: String
    let stats: CareerStats
    let isCurrentUser: Bool
}

struct LeaderboardRowView: View {
    let rank: Int
    let entry: LeaderboardEntry
    let category: LeaderboardView.LeaderboardCategory

    var displayValue: String {
        switch category {
        case .points:
            return String(format: "%.1f PPG", entry.stats.averagePoints)
        case .rebounds:
            return String(format: "%.1f RPG", entry.stats.averageRebounds)
        case .assists:
            return String(format: "%.1f APG", entry.stats.averageAssists)
        case .steals:
            return String(format: "%.1f SPG", entry.stats.averageSteals)
        case .blocks:
            return String(format: "%.1f BPG", entry.stats.averageBlocks)
        case .fieldGoal:
            return String(format: "%.1f%%", entry.stats.averageFGPercentage)
        case .threePoint:
            return String(format: "%.1f%%", entry.stats.average3PPercentage)
        case .wins:
            return "\(entry.stats.wins) W"
        }
    }

    var rankColor: Color {
        switch rank {
        case 1: return .yellow
        case 2: return .gray
        case 3: return .brown
        default: return .blue
        }
    }

    var body: some View {
        HStack(spacing: 15) {
            // Rank
            ZStack {
                Circle()
                    .fill(rankColor)
                    .frame(width: 40, height: 40)

                if rank <= 3 {
                    Image(systemName: "trophy.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 18))
                } else {
                    Text("\(rank)")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }

            // Player Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(entry.name)
                        .font(.headline)
                    if entry.isCurrentUser {
                        Text("(You)")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }

                Text("\(entry.stats.totalGames) games • \(entry.stats.wins)-\(entry.stats.losses)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Stat Value
            Text(displayValue)
                .font(.title3)
                .bold()
                .foregroundColor(.blue)
        }
        .padding()
        .background(entry.isCurrentUser ? Color.blue.opacity(0.1) : Color.gray.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(entry.isCurrentUser ? Color.blue : Color.clear, lineWidth: 2)
        )
    }
}
