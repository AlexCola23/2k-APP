import SwiftUI
import SwiftData

struct ManualEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var game: Game

    init(game: Game? = nil) {
        _game = State(initialValue: game ?? Game())
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Game Info") {
                    TextField("Player Name", text: $game.playerName)
                    TextField("Team Name", text: $game.teamName)
                    TextField("Opponent Team", text: $game.opponentTeam)
                    DatePicker("Date", selection: $game.date, displayedComponents: .date)
                }

                Section("Score") {
                    HStack {
                        Text("Team Score")
                        Spacer()
                        TextField("Score", value: $game.teamScore, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                    }

                    HStack {
                        Text("Opponent Score")
                        Spacer()
                        TextField("Score", value: $game.opponentScore, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                    }

                    Toggle("Win", isOn: $game.isWin)
                }

                Section("Basic Stats") {
                    StatRow(label: "Points", value: $game.points)
                    StatRow(label: "Rebounds", value: $game.rebounds)
                    StatRow(label: "Assists", value: $game.assists)
                    StatRow(label: "Steals", value: $game.steals)
                    StatRow(label: "Blocks", value: $game.blocks)
                }

                Section("Shooting") {
                    HStack {
                        Text("Field Goals")
                        Spacer()
                        TextField("Made", value: $game.fieldGoalsMade, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 50)
                        Text("/")
                        TextField("Att", value: $game.fieldGoalsAttempted, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 50)
                    }

                    HStack {
                        Text("3-Pointers")
                        Spacer()
                        TextField("Made", value: $game.threePointersMade, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 50)
                        Text("/")
                        TextField("Att", value: $game.threePointersAttempted, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 50)
                    }

                    HStack {
                        Text("Free Throws")
                        Spacer()
                        TextField("Made", value: $game.freeThrowsMade, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 50)
                        Text("/")
                        TextField("Att", value: $game.freeThrowsAttempted, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 50)
                    }
                }

                Section("Other") {
                    StatRow(label: "Turnovers", value: $game.turnovers)
                    StatRow(label: "Fouls", value: $game.fouls)
                    StatRow(label: "Minutes", value: $game.minutes)
                }
            }
            .navigationTitle("Enter Stats")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveGame()
                    }
                    .disabled(game.playerName.isEmpty)
                }
            }
        }
    }

    private func saveGame() {
        modelContext.insert(game)
        try? modelContext.save()
        dismiss()
    }
}

struct StatRow: View {
    let label: String
    @Binding var value: Int

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            TextField("0", value: $value, format: .number)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 60)
        }
    }
}
