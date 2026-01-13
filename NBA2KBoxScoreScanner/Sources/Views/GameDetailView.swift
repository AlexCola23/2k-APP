import SwiftUI
import SwiftData

struct GameDetailView: View {
    let game: Game
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingDeleteAlert = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Game Header
                VStack(spacing: 10) {
                    Text(game.date, style: .date)
                        .font(.headline)
                        .foregroundColor(.secondary)

                    if !game.teamName.isEmpty && !game.opponentTeam.isEmpty {
                        HStack(spacing: 15) {
                            VStack {
                                Text(game.teamName)
                                    .font(.title3)
                                    .bold()
                                Text("\(game.teamScore)")
                                    .font(.largeTitle)
                                    .bold()
                            }

                            Text("vs")
                                .foregroundColor(.secondary)

                            VStack {
                                Text(game.opponentTeam)
                                    .font(.title3)
                                    .bold()
                                Text("\(game.opponentScore)")
                                    .font(.largeTitle)
                                    .bold()
                            }
                        }

                        Text(game.isWin ? "WIN" : "LOSS")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 8)
                            .background(game.isWin ? Color.green : Color.red)
                            .cornerRadius(20)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.ultraThinMaterial)
                .cornerRadius(15)

                // Stats
                VStack(alignment: .leading, spacing: 15) {
                    Text("Stats")
                        .font(.title2)
                        .bold()

                    HStack(spacing: 20) {
                        DetailStatBox(value: "\(game.points)", label: "PTS", color: .blue)
                        DetailStatBox(value: "\(game.rebounds)", label: "REB", color: .green)
                        DetailStatBox(value: "\(game.assists)", label: "AST", color: .orange)
                    }

                    HStack(spacing: 20) {
                        DetailStatBox(value: "\(game.steals)", label: "STL", color: .purple)
                        DetailStatBox(value: "\(game.blocks)", label: "BLK", color: .red)
                        DetailStatBox(value: "\(game.minutes)", label: "MIN", color: .gray)
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(15)

                // Shooting Stats
                VStack(alignment: .leading, spacing: 15) {
                    Text("Shooting")
                        .font(.title2)
                        .bold()

                    DetailShootingRow(
                        label: "Field Goals",
                        made: game.fieldGoalsMade,
                        attempted: game.fieldGoalsAttempted,
                        percentage: game.fieldGoalPercentage
                    )

                    DetailShootingRow(
                        label: "3-Pointers",
                        made: game.threePointersMade,
                        attempted: game.threePointersAttempted,
                        percentage: game.threePointPercentage
                    )

                    DetailShootingRow(
                        label: "Free Throws",
                        made: game.freeThrowsMade,
                        attempted: game.freeThrowsAttempted,
                        percentage: game.freeThrowPercentage
                    )
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(15)

                // Other Stats
                VStack(alignment: .leading, spacing: 15) {
                    Text("Other")
                        .font(.title2)
                        .bold()

                    HStack(spacing: 20) {
                        DetailStatBox(value: "\(game.turnovers)", label: "TO", color: .red)
                        DetailStatBox(value: "\(game.fouls)", label: "PF", color: .orange)
                        Spacer()
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(15)

                Button(role: .destructive) {
                    showingDeleteAlert = true
                } label: {
                    Label("Delete Game", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .padding(.top)
            }
            .padding()
        }
        .navigationTitle(game.playerName.isEmpty ? "Game Details" : game.playerName)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Delete Game", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteGame()
            }
        } message: {
            Text("Are you sure you want to delete this game? This action cannot be undone.")
        }
    }

    private func deleteGame() {
        modelContext.delete(game)
        try? modelContext.save()
        dismiss()
    }
}

struct DetailStatBox: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack {
            Text(value)
                .font(.title)
                .bold()
                .foregroundColor(color)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(10)
    }
}

struct DetailShootingRow: View {
    let label: String
    let made: Int
    let attempted: Int
    let percentage: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(label)
                    .font(.subheadline)
                Spacer()
                Text("\(made)/\(attempted)")
                    .font(.headline)
                Text("(\(String(format: "%.1f%%", percentage)))")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            ProgressView(value: min(percentage / 100, 1.0))
                .tint(percentageColor(percentage))
        }
    }

    private func percentageColor(_ percentage: Double) -> Color {
        switch percentage {
        case 50...: return .green
        case 40..<50: return .orange
        default: return .red
        }
    }
}
