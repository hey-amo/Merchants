import SwiftUI
import MerchantsGame

/// Main game board screen displaying marketplace, fleet, hand, and action buttons.
struct GameBoardScreen: View {
    @EnvironmentObject var viewModel: GameViewModel

    var body: some View {
        ZStack {
            Color.clear
                .ignoresSafeArea()

            ScrollViewReader { proxy in
                VStack(spacing: 10) {
                    if let state = viewModel.currentState {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Player: \(viewModel.currentPlayer?.rawValue ?? "?")")
                                    .font(.headline)
                                    .accessibilityIdentifier("game.current-player")

                                Text("Phase: \(viewModel.gamePhase)")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                    .accessibilityIdentifier("game.board")
                            }

                            Spacer()

                            VStack(alignment: .trailing, spacing: 4) {
                                if state.turn != nil {
                                    Text("Turn In Progress")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    Button("Show actions") {
                                        proxy.scrollTo("game.actions", anchor: .top)
                                    }
                                    .font(.subheadline)
                                }
                            }
                        }
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                        .padding()
                    }

                    ScrollView {
                        VStack(spacing: 12) {
                            MarketplaceView(marketplace: viewModel.currentState?.marketplace)

                            PlayerShipsView(fleet: viewModel.currentSeat.flatMap { seat in
                                viewModel.currentState.map { $0.fleets[seat] }
                            })

                            PlayerHandView(hand: viewModel.currentSeat.flatMap { seat in
                                viewModel.currentState.map { $0.hands[seat] }
                            })

                            if let state = viewModel.currentState {
                                CoinsDisplayView(
                                    bank: state.bank,
                                    players: state.configuration.playerIDs,
                                    currentPlayer: viewModel.currentPlayer
                                )
                            }

                            Divider()
                                .padding()

                            ActionButtonsView(actions: viewModel.legalActions)
                                .id("game.actions")
                        }
                    }

                    Spacer()

                    if let error = viewModel.errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.circle.fill")
                                .foregroundColor(.red)

                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                                .lineLimit(2)

                            Spacer()
                        }
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                        .padding()
                    }
                }
                .padding(10)
            }
        }
    }
}

#Preview {
    GameBoardScreen()
        .environmentObject(GameViewModel())
}
