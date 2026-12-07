import SwiftUI
import MerchantsGame

/// Screen for the Cube Snake Draft phase.
struct CubeDraftScreen: View {
    @EnvironmentObject var viewModel: GameViewModel

    var body: some View {
        VStack(spacing: 16) {
            Text("Cube Snake Draft")
                .font(.title2).fontWeight(.bold)

            if let player = viewModel.currentPlayer {
                Text("Current Player: \(player.rawValue)\(viewModel.isBotTurn ? " (Bot)" : "")")
                    .font(.headline)
                    .accessibilityIdentifier("game.current-player")
            }

            if let state = viewModel.currentState {
                let picks = state.draft.picksMade
                let total = state.configuration.playerIDs.count * 2
                Text("Draft progress: \(picks) of \(total) cubes")
                    .font(.subheadline)
                    .accessibilityLabel("Draft progress, \(total) cubes")
                    .accessibilityValue("\(picks)")
                    .accessibilityIdentifier("draft.progress")
            }

            if viewModel.isProcessing {
                ProgressView(viewModel.isBotTurn ? "Bot is choosing…" : "Updating draft…")
            } else if viewModel.legalActions.isEmpty {
                Text("No draft actions available.")
                    .foregroundColor(.secondary)
                Button("Retry") { Task { await viewModel.retry() } }
            } else {
                Text("Choose a cube and ship:").font(.headline)
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(viewModel.legalActions.indices, id: \.self) { index in
                            if case .draftCube(let good, let ship) = viewModel.legalActions[index] {
                                Button {
                                    Task { await viewModel.sendAction(.draftCube(good: good, ship: ship)) }
                                } label: {
                                    HStack {
                                        Circle().fill(colorForGood(good)).frame(width: 20, height: 20)
                                        Text("Draft \(good.description) on Ship \(ship + 1)")
                                        Spacer()
                                    }
                                    .padding()
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(8)
                                }
                                .disabled(viewModel.isProcessing || viewModel.isBotTurn)
                                .accessibilityIdentifier("draft.action.\(String(describing: good)).\(ship)")
                            }
                        }
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding()
    }

    private func colorForGood(_ good: GoodType) -> Color {
        switch good {
        case .sugar: return Color(red: 1.0, green: 0.8, blue: 0.8)
        case .indigo: return Color(red: 0.3, green: 0.3, blue: 0.8)
        case .spices: return Color(red: 0.8, green: 0.4, blue: 0.2)
        case .tea: return Color(red: 0.6, green: 0.8, blue: 0.4)
        case .silk: return Color(red: 0.9, green: 0.5, blue: 0.8)
        case .lumber: return Color(red: 0.6, green: 0.4, blue: 0.2)
        }
    }
}

extension GoodType {
    var description: String {
        switch self {
        case .sugar: return "Sugar"
        case .indigo: return "Indigo"
        case .spices: return "Spices"
        case .tea: return "Tea"
        case .silk: return "Silk"
        case .lumber: return "Lumber"
        }
    }
}

#Preview {
    CubeDraftScreen().environmentObject(GameViewModel())
}
