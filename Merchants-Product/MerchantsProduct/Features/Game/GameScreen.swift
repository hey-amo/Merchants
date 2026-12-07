import SwiftUI
import MerchantsGame_App

struct GameLaunchConfiguration: Hashable {
    let playerCount: Int
    let botSeats: Set<Int>
}

struct GameScreen: View {
    let configuration: GameLaunchConfiguration
    let onMenu: () -> Void

    @StateObject private var viewModel = GameViewModel()
    @State private var hasStarted = false
    @State private var didFinishStarting = false
    @State private var isStarting = false

    var body: some View {
        Group {
            if !didFinishStarting || isStarting || (viewModel.isProcessing && viewModel.currentState == nil) {
                ProgressView("Starting game")
            } else if viewModel.currentState != nil {
                ContentView(onMenu: onMenu)
                    .environmentObject(viewModel)
            } else {
                ContentUnavailableView {
                    Label("Could not start game", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(viewModel.errorMessage ?? "The game could not be started.")
                } actions: {
                    Button("Retry") {
                        Task { await startGame() }
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .navigationTitle("Game")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            guard !hasStarted else { return }
            hasStarted = true
            await startGame()
        }
    }

    private func startGame() async {
        isStarting = true
        await viewModel.startGame(
            playerCount: configuration.playerCount,
            botSeats: configuration.botSeats
        )
        isStarting = false
        didFinishStarting = true
    }
}
