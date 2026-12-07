import SwiftUI
import MerchantsGame

/// Displays all players' current bank balances.
public struct CoinsDisplayView: View {
    let bank: Bank
    let players: [PlayerID]
    let currentPlayer: PlayerID?

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Coins")
                .font(.headline)

            VStack(spacing: 8) {
                ForEach(players, id: \.self) { player in
                    PlayerCoinRow(
                        player: player,
                        coins: bank.standings[player]?.available,
                        isCurrentPlayer: player == currentPlayer
                    )
                }
            }
        }
        .padding()
    }
}

/// Individual player coin row showing their balance.
private struct PlayerCoinRow: View {
    let player: PlayerID
    let coins: Int?
    let isCurrentPlayer: Bool

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(player.rawValue)
                        .font(.body)
                        .fontWeight(isCurrentPlayer ? .bold : .semibold)

                    if isCurrentPlayer {
                        Image(systemName: "circle.fill")
                            .font(.caption2)
                            .foregroundColor(.blue)
                    }
                }

                if isCurrentPlayer {
                    Text("Current Player")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                if let coins {
                    Text("\(coins)")
                        .font(.headline)
                        .fontWeight(.bold)
                    Text("coins")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    Text("Balance unavailable")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(10)
        .background(backgroundColor)
        .cornerRadius(6)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(player.rawValue)\(isCurrentPlayer ? ", current player" : "")")
        .accessibilityValue(coins.map { "\($0) coins" } ?? "Balance unavailable")
        .accessibilityIdentifier("game.coins.\(player.rawValue)")
    }

    private var backgroundColor: Color {
        if isCurrentPlayer {
            return Color.blue.opacity(0.15)
        } else {
            return Color.gray.opacity(0.08)
        }
    }
}

#Preview {
    let players = [PlayerID("Player1"), PlayerID("Player2")]
    if let bank = try? Bank(playerIDs: players) {
        CoinsDisplayView(bank: bank, players: players, currentPlayer: players[0])
    }
}
