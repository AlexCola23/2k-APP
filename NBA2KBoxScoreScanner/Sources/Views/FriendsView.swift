import SwiftUI
import SwiftData

struct FriendsView: View {
    @Query private var friends: [Friend]
    @Query private var myGames: [Game]
    @Environment(\.modelContext) private var modelContext

    @State private var showingAddFriend = false

    var body: some View {
        NavigationStack {
            Group {
                if friends.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "person.2.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("No Friends Yet")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Add friends to compare stats and compete on the leaderboard!")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        Button("Add Friend") {
                            showingAddFriend = true
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        ForEach(friends) { friend in
                            NavigationLink(destination: FriendDetailView(friend: friend, myGames: myGames)) {
                                FriendRowView(friend: friend)
                            }
                        }
                        .onDelete(perform: deleteFriends)
                    }
                }
            }
            .navigationTitle("Friends")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddFriend = true
                    } label: {
                        Image(systemName: "person.badge.plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddFriend) {
                AddFriendView()
            }
        }
    }

    private func deleteFriends(at offsets: IndexSet) {
        for index in offsets {
            let friend = friends[index]
            modelContext.delete(friend)
        }
        try? modelContext.save()
    }
}

struct FriendRowView: View {
    let friend: Friend

    private var stats: CareerStats {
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

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text(friend.name)
                    .font(.headline)

                Text("@\(friend.username)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                if !friend.sharedGames.isEmpty {
                    HStack(spacing: 15) {
                        Label(String(format: "%.1f", stats.averagePoints), systemImage: "basketball.fill")
                            .font(.caption)
                        Label(String(format: "%.1f", stats.averageRebounds), systemImage: "arrow.down.circle.fill")
                            .font(.caption)
                        Label(String(format: "%.1f", stats.averageAssists), systemImage: "person.2.fill")
                            .font(.caption)
                    }
                    .foregroundColor(.blue)
                }
            }

            Spacer()

            if !friend.sharedGames.isEmpty {
                VStack(alignment: .trailing) {
                    Text("\(stats.totalGames)")
                        .font(.title2)
                        .bold()
                    Text("games")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct AddFriendView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var username = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Friend Info") {
                    TextField("Name", text: $name)
                    TextField("Username", text: $username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section {
                    Text("In a production app, this would connect to a backend service to find and add friends by username. For now, you can manually add friends and their stats will be tracked locally.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Add Friend")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        addFriend()
                    }
                    .disabled(name.isEmpty || username.isEmpty)
                }
            }
        }
    }

    private func addFriend() {
        let friend = Friend(
            name: name,
            username: username,
            sharedGames: generateSampleGames()
        )
        modelContext.insert(friend)
        try? modelContext.save()
        dismiss()
    }

    // Generate sample games for demo purposes
    private func generateSampleGames() -> [SharedGame] {
        let sampleGames = (0..<10).map { i in
            SharedGame(
                id: UUID(),
                date: Calendar.current.date(byAdding: .day, value: -i, to: Date()) ?? Date(),
                playerName: name,
                points: Int.random(in: 15...35),
                rebounds: Int.random(in: 5...15),
                assists: Int.random(in: 3...12),
                steals: Int.random(in: 0...5),
                blocks: Int.random(in: 0...4),
                fieldGoalsMade: Int.random(in: 6...15),
                fieldGoalsAttempted: Int.random(in: 12...25),
                threePointersMade: Int.random(in: 2...8),
                threePointersAttempted: Int.random(in: 5...15),
                isWin: Bool.random()
            )
        }
        return sampleGames
    }
}
