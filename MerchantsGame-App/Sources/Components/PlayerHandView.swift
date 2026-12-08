import SwiftUI
import MerchantsGame

/// Displays the player's hand of goods cards organized by color with counts.
/// Shows all goods types and the count of cards for each type.
public struct PlayerHandView: View {
    let hand: Hand?

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Hand")
                .font(.headline)

            if let hand = hand {
                if hand.count == 0 {
                    Text("Hand is empty")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .italic()
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(GoodType.allCases.enumerated()), id: \.element) { index, good in
                            if index > 0 {
                                Divider()
                            }
                            let count = hand.count(of: good)
                            GoodsCardRow(good: good, count: count)
                        }
                    }
                }
            } else {
                Text("No hand data")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
    }
}

/// One inventory row showing a goods type and its card count.
private struct GoodsCardRow: View {
    let good: GoodType
    let count: Int

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(goodColor)
                .frame(width: 36, height: 36)
                .overlay(
                    Text(goodLabel)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                )

            Text(goodName)
                .font(.body.weight(.medium))

            Spacer()

            Text("\(count) card\(count == 1 ? "" : "s")")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(count > 0 ? Color.green : Color.gray)
        }
        .padding(.vertical, 8)
    }

    private var goodColor: Color {
        switch good {
        case .sugar:
            return Color(red: 1.0, green: 0.8, blue: 0.0) // Yellow
        case .indigo:
            return Color(red: 0.3, green: 0.4, blue: 0.8) // Blue
        case .spices:
            return Color(red: 0.9, green: 0.3, blue: 0.0) // Orange
        case .tea:
            return Color(red: 0.0, green: 0.6, blue: 0.3) // Green
        case .silk:
            return Color(red: 0.9, green: 0.0, blue: 0.9) // Magenta
        case .lumber:
            return Color(red: 0.6, green: 0.3, blue: 0.0) // Brown
        }
    }

    private var goodLabel: String {
        switch good {
        case .sugar: return "S"
        case .indigo: return "I"
        case .spices: return "Sp"
        case .tea: return "T"
        case .silk: return "Sk"
        case .lumber: return "L"
        }
    }

    private var goodName: String {
        switch good {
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
    VStack {
        PlayerHandView(hand: nil)
        Divider()
        // Preview with sample data
        PlayerHandView(
            hand: {
                var hand = Hand()
                try? hand.add([GoodsCard(good: .sugar), GoodsCard(good: .sugar)], limit: 10)
                try? hand.add([GoodsCard(good: .indigo)], limit: 10)
                try? hand.add([GoodsCard(good: .spices), GoodsCard(good: .spices), GoodsCard(good: .spices)], limit: 10)
                return hand
            }()
        )
    }
}
