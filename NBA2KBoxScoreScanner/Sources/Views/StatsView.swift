import SwiftUI
import SwiftData

struct StatsView: View {
    @Query(sort: \Game.date, order: .reverse) private var games: [Game]
    @State private var showingCameraView = false

    private var careerStats: CareerStats {
        CareerStats.from(games: games)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Career Stats Header
                    VStack(spacing: 10) {
                        Text("Career Stats")
                            .font(.title2)
                            .bold()

                        HStack(spacing: 30) {
                            StatBubble(
                                value: String(format: "%.1f", careerStats.averagePoints),
                                label: "PPG",
                                color: .blue
                            )
                            StatBubble(
                                value: String(format: "%.1f", careerStats.averageRebounds),
                                label: "RPG",
                                color: .green
                            )
                            StatBubble(
                                value: String(format: "%.1f", careerStats.averageAssists),
                                label: "APG",
                                color: .orange
                            )
                        }

                        HStack(spacing: 30) {
                            VStack {
                                Text("\(careerStats.wins)-\(careerStats.losses)")
                                    .font(.title3)
                                    .bold()
                                Text("Record")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            VStack {
                                Text(String(format: "%.1f%%", careerStats.winPercentage))
                                    .font(.title3)
                                    .bold()
                                Text("Win %")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            VStack {
                                Text("\(careerStats.totalGames)")
                                    .font(.title3)
                                    .bold()
                                Text("Games")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.top, 10)
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(15)
                    .padding(.horizontal)

                    // Shooting Stats
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Shooting Averages")
                            .font(.headline)
                            .padding(.horizontal)

                        VStack(spacing: 8) {
                            ShootingRow(
                                label: "FG%",
                                percentage: careerStats.averageFGPercentage,
                                color: .blue
                            )
                            ShootingRow(
                                label: "3P%",
                                percentage: careerStats.average3PPercentage,
                                color: .purple
                            )
                            ShootingRow(
                                label: "FT%",
                                percentage: careerStats.averageFTPercentage,
                                color: .green
                            )
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(15)
                        .padding(.horizontal)
                    }

                    // Recent Games
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Recent Games")
                            .font(.headline)
                            .padding(.horizontal)

                        if games.isEmpty {
                            VStack(spacing: 15) {
                                Image(systemName: "basketball")
                                    .font(.system(size: 50))
                                    .foregroundColor(.gray)
                                Text("No games yet")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                Text("Tap the camera button to scan your first box score!")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(40)
                            .background(.ultraThinMaterial)
                            .cornerRadius(15)
                            .padding(.horizontal)
                        } else {
                            ForEach(games.prefix(10)) { game in
                                NavigationLink(destination: GameDetailView(game: game)) {
                                    GameRowView(game: game)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("My Stats")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingCameraView = true
                    } label: {
                        Image(systemName: "camera.fill")
                    }
                }
            }
            .sheet(isPresented: $showingCameraView) {
                CameraView()
            }
        }
    }
}

struct StatBubble: View {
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
    }
}

struct ShootingRow: View {
    let label: String
    let percentage: Double
    let color: Color

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .frame(width: 50, alignment: .leading)

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color.gray.opacity(0.2))

                    RoundedRectangle(cornerRadius: 5)
                        .fill(color)
                        .frame(width: geometry.size.width * min(percentage / 100, 1.0))
                }
            }
            .frame(height: 20)

            Text(String(format: "%.1f%%", percentage))
                .font(.subheadline)
                .bold()
                .frame(width: 60, alignment: .trailing)
        }
    }
}

struct GameRowView: View {
    let game: Game

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(game.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)

                if !game.teamName.isEmpty && !game.opponentTeam.isEmpty {
                    Text("\(game.teamName) vs \(game.opponentTeam)")
                        .font(.subheadline)
                        .foregroundColor(.primary)
                }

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

            VStack(alignment: .trailing) {
                if game.teamScore > 0 || game.opponentScore > 0 {
                    Text("\(game.teamScore)-\(game.opponentScore)")
                        .font(.headline)
                }

                Text(game.isWin ? "W" : "L")
                    .font(.caption)
                    .bold()
                    .foregroundColor(.white)
                    .frame(width: 30, height: 30)
                    .background(game.isWin ? Color.green : Color.red)
                    .clipShape(Circle())
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(10)
    }
}
