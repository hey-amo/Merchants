import SwiftUI

/// Screen for setting up a new game and selecting the number of players.
public struct GameSetupScreen: View {
    @EnvironmentObject var viewModel: GameViewModel
    @State var selectedPlayerCount = 2
    @State private var botSeats: Set<Int> = []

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

            ForEach(0..<selectedPlayerCount, id: \.self) { seat in
                Toggle("Player \(seat + 1) is a bot", isOn: Binding(
                    get: { botSeats.contains(seat) },
                    set: { isBot in
                        if isBot { botSeats.insert(seat) } else { botSeats.remove(seat) }
                    }
                ))
            }

            Button("Start Draft") {
                Task {
                    await viewModel.startGame(
                        playerCount: selectedPlayerCount,
                        botSeats: botSeats.filter { $0 < selectedPlayerCount }
                    )
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.isProcessing)

            Spacer()
        }
        .padding()
    }
}

#Preview {
    GameSetupScreen()
        .environmentObject(GameViewModel())
}
