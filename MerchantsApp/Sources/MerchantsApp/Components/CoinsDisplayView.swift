import SwiftUI
import MerchantsGame

/// Displays the current player's coins and all players' coin balances.
/// Highlights the current player in the standings list.
public struct CoinsDisplayView: View {
    let standings: Standings?
    let currentPlayer: PlayerID?

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Coins")
                .font(.headline)

            if let standings = standings {
                VStack(spacing: 8) {
                    ForEach(standings.entries, id: \.player) { entry in
                        PlayerCoinRow(
                            player: entry.player,
                            coins: entry.balance.available,
                            isCurrentPlayer: entry.player == currentPlayer,
                            isWinner: standings.winners.contains(entry.player)
                        )
                    }
                }
            } else {
                Text("No standings data")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
    }
}

/// Individual player coin row showing their balance and winner status.
private struct PlayerCoinRow: View {
    let player: PlayerID
    let coins: Int
    let isCurrentPlayer: Bool
    let isWinner: Bool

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
                    
                    if isWinner {
                        Image(systemName: "crown.fill")
                            .font(.caption)
                            .foregroundColor(.yellow)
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
                Text("\(coins)")
                    .font(.headline)
                    .fontWeight(.bold)
                Text("coins")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(10)
        .background(backgroundColor)
        .cornerRadius(6)
    }

    private var backgroundColor: Color {
        if isCurrentPlayer {
            return Color.blue.opacity(0.15)
        } else if isWinner {
            return Color.yellow.opacity(0.1)
        } else {
            return Color.gray.opacity(0.08)
        }
    }
}

#Preview {
    CoinsDisplayView(standings: nil, currentPlayer: nil)
}
