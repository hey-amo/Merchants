import SwiftUI

/// Screen displayed when the game ends, showing final standings and winners.
public struct GameOverScreen: View {
    @EnvironmentObject var viewModel: GameViewModel

    public var body: some View {
        VStack(spacing: 20) {
            Text("Game Over!")
                .font(.title)

            if let standings = viewModel.standings {
                Text("Winners: \(standings.winners.map { $0.rawValue }.joined(separator: ", "))")
                    .font(.headline)

                List {
                    ForEach(standings.entries, id: \.player) { entry in
                        HStack {
                            Text(entry.player.rawValue)
                            Spacer()
                            Text("\(entry.balance.available) coins")
                        }
                    }
                }
            } else {
                Text("Loading final standings...")
                    .font(.body)
                    .foregroundColor(.gray)
            }

            HStack(spacing: 20) {
                Button("Play Again") {
                    Task {
                        await viewModel.startGame(playerCount: 2)
                    }
                }
                .buttonStyle(.borderedProminent)

                Button("Menu") {
                    viewModel.gamePhase = "Setup"
                }
                .buttonStyle(.bordered)
            }

            Spacer()
        }
        .padding()
    }
}

#Preview {
    GameOverScreen()
        .environmentObject(GameViewModel())
}
