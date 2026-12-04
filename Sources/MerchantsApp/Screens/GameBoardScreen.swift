import SwiftUI
import MerchantsGame

/// Main game board screen displaying marketplace, fleet, hand, and action buttons.
struct GameBoardScreen: View {
    @EnvironmentObject var viewModel: GameViewModel

    var body: some View {
        ZStack {
            Color.clear
                .ignoresSafeArea()

            VStack(spacing: 10) {
                // Top: Player info header
                if let state = viewModel.currentState {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Player: \(viewModel.currentPlayer?.rawValue ?? "?")")
                                .font(.headline)

                            Text("Phase: \(viewModel.gamePhase)")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            if let turn = state.turn {
                                Text("Turn In Progress")
                                    .font(.caption)
                                    .foregroundColor(.gray)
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
                        // Marketplace section
                        MarketplaceView(marketplace: viewModel.currentState?.marketplace)

                        HStack(spacing: 10) {
                            // Left: Fleet
                            VStack {
                                PlayerShipsView(fleet: viewModel.currentState?.fleets.first)
                            }
                            .frame(maxWidth: .infinity)

                            // Right: Hand + Coins
                            VStack(spacing: 10) {
                                PlayerHandView(hand: viewModel.currentState?.hands.first)

                                // Coins summary
                                if let state = viewModel.currentState {
                                    let standings = try? state.ending.standings(
                                        players: state.configuration.playerIDs,
                                        bank: state.bank
                                    )
                                    CoinsDisplayView(
                                        standings: standings,
                                        currentPlayer: viewModel.currentPlayer
                                    )
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }

                        Divider()
                            .padding()

                        // Action buttons
                        ActionButtonsView(actions: viewModel.legalActions)
                    }
                }

                Spacer()

                // Error message display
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

#Preview {
    GameBoardScreen()
        .environmentObject(GameViewModel())
}
