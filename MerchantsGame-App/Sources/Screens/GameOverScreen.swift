import SwiftUI

/// Screen displayed when the game ends, showing final standings and winners.
public struct GameOverScreen: View {
    @EnvironmentObject var viewModel: GameViewModel
    private let onMenu: (() -> Void)?

    public init(onMenu: (() -> Void)? = nil) {
        self.onMenu = onMenu
    }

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
                Text(viewModel.isProcessing ? "Loading final standings..." : "Final standings unavailable.")
                    .font(.body)
                    .foregroundColor(.gray)
                if !viewModel.isProcessing {
                    Button("Retry") { Task { await viewModel.retry() } }
                }
            }

            HStack(spacing: 20) {
                Button("Play Again") {
                    Task {
                        // Get the player count from the previous game's configuration
                        let playerCount = viewModel.currentState?.configuration.playerIDs.count ?? 2
                        let botSeats = viewModel.botSeats
                        viewModel.resetGame()
                        await viewModel.startGame(playerCount: playerCount, botSeats: botSeats)
                    }
                }
                .buttonStyle(.borderedProminent)

                Button("Menu") {
                    if let onMenu {
                        onMenu()
                    } else {
                        viewModel.resetGame()
                    }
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
