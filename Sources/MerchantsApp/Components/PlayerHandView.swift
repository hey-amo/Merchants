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
                        .foregroundColor(.gray)
                        .italic()
                } else {
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 8),
                            GridItem(.flexible(), spacing: 8),
                            GridItem(.flexible(), spacing: 8)
                        ],
                        spacing: 8
                    ) {
                        ForEach(GoodType.allCases, id: \.self) { good in
                            let count = hand.count(of: good)
                            GoodsCardIndicator(good: good, count: count)
                        }
                    }
                }
            } else {
                Text("No hand data")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
    }
}

/// Individual goods card indicator showing the good type and count.
private struct GoodsCardIndicator: View {
    let good: GoodType
    let count: Int

    var body: some View {
        VStack(spacing: 6) {
            Circle()
                .fill(goodColor)
                .frame(height: 40)
                .overlay(
                    Text(goodLabel)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                )

            Text(goodName)
                .font(.caption)
                .fontWeight(.semibold)
                .lineLimit(1)

            if count > 0 {
                Text("\(count) card\(count == 1 ? "" : "s")")
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundColor(count > 0 ? .green : .gray)
            } else {
                Text("-")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding(8)
        .background(goodColor.opacity(0.1))
        .cornerRadius(6)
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
