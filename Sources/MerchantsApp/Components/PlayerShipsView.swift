import SwiftUI
import MerchantsGame

/// Displays the current player's ships with their loaded goods cubes.
/// Shows ship capacity and current cube count for each ship.
public struct PlayerShipsView: View {
    let fleet: Fleet?

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Ships")
                .font(.headline)

            if let fleet = fleet {
                if fleet.ships.isEmpty {
                    Text("No ships")
                        .font(.caption)
                        .foregroundColor(.gray)
                } else {
                    ForEach(0..<fleet.ships.count, id: \.self) { idx in
                        let ship = fleet.ships[idx]
                        ShipRowView(ship: ship, index: idx)
                    }
                }
            } else {
                Text("No fleet data")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
    }
}

/// Individual ship row showing capacity and loaded cubes.
private struct ShipRowView: View {
    let ship: Ship
    let index: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Ship \(index + 1)")
                    .font(.body)
                    .fontWeight(.semibold)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Capacity: \(ship.kind.capacity)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(ship.cargo.count)/\(ship.kind.capacity) loaded")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }

            if ship.cargo.isEmpty {
                Text("Empty")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .italic()
            } else {
                HStack(spacing: 8) {
                    ForEach(0..<ship.cargo.count, id: \.self) { cubeIdx in
                        let cube = ship.cargo[cubeIdx]
                        GoodsCubeIndicator(good: cube.good)
                    }
                }
            }
        }
        .padding(8)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(6)
    }
}

/// Small indicator showing a goods type with its color.
private struct GoodsCubeIndicator: View {
    let good: GoodType

    var body: some View {
        VStack(spacing: 2) {
            Circle()
                .fill(goodColor)
                .frame(width: 20, height: 20)
            Text(goodLabel)
                .font(.caption2)
        }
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
}

#Preview {
    VStack {
        PlayerShipsView(fleet: nil)
        Divider()
        // Preview with sample data
        PlayerShipsView(
            fleet: {
                var fleet = Fleet()
                try? fleet.load(GoodsCube(good: .sugar), onto: 0)
                try? fleet.load(GoodsCube(good: .indigo), onto: 1)
                try? fleet.load(GoodsCube(good: .spices), onto: 1)
                return fleet
            }()
        )
    }
}
