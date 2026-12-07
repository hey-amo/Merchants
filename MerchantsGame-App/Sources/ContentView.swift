import SwiftUI

/// Simple router view that displays content based on the current game phase.
public struct ContentView: View {
    @EnvironmentObject var viewModel: GameViewModel
    private let onMenu: (() -> Void)?

    /// Returns to the host's menu when supplied; otherwise the prototype resets to setup.
    public init(onMenu: (() -> Void)? = nil) {
        self.onMenu = onMenu
    }

    public var body: some View {
        Group {
            if viewModel.currentState == nil {
                // Loading state - game hasn't started
                GameSetupScreen()
                    .environmentObject(viewModel)
            } else {
                // Game is active - route based on phase
                switch viewModel.gamePhase {
                case "Draft":
                    CubeDraftScreen()
                        .environmentObject(viewModel)
                case "Play":
                    GameBoardScreen()
                        .environmentObject(viewModel)
                case "GameOver":
                    GameOverScreen(onMenu: onMenu)
                        .environmentObject(viewModel)
                default:
                    UnknownPhaseView(phase: viewModel.gamePhase)
                        .environmentObject(viewModel)
                }
            }
        }
        .alert("Error", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            if let error = viewModel.errorMessage {
                Text(error)
            }
        }
    }
}

/// Placeholder for unknown game phases.
struct UnknownPhaseView: View {
    let phase: String

    var body: some View {
        VStack(spacing: 20) {
            Text("Unknown Phase")
                .font(.title)

            Text("Phase: \(phase)")
                .font(.body)
                .foregroundColor(.gray)

            Text("Unexpected phase encountered")
                .font(.caption)
                .foregroundColor(.gray)
                .padding()
        }
        .padding()
    }
}

#Preview {
    ContentView()
        .environmentObject(GameViewModel())
}
