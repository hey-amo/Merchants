import SwiftUI

/// Screen for setting up a new game and selecting the number of players.
public struct GameSetupScreen: View {
    @EnvironmentObject var viewModel: GameViewModel
    @State var selectedPlayerCount = 2

    public var body: some View {
        VStack(spacing: 20) {
            Text("New Game")
                .font(.title)

            Text("How many players?")

            HStack {
                ForEach(2...4, id: \.self) { count in
                    Button("\(count)") {
                        selectedPlayerCount = count
                    }
                    .buttonStyle(.bordered)
                }
            }

            Button("Start Draft") {
                Task {
                    await viewModel.startGame(playerCount: selectedPlayerCount)
                }
            }
            .buttonStyle(.borderedProminent)

            Spacer()
        }
        .padding()
    }
}

#Preview {
    GameSetupScreen()
        .environmentObject(GameViewModel())
}
