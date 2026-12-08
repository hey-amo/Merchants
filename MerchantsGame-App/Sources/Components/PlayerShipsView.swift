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
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(0..<fleet.ships.count, id: \.self) { idx in
                        let ship = fleet.ships[idx]
                        ShipRowView(ship: ship, index: idx)
                        if idx < fleet.ships.count - 1 {
                            Divider()
                        }
                    }
                }
            } else {
                Text("No fleet data")
                    .font(.caption)
                    .foregroundStyle(.secondary)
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
        HStack(spacing: 12) {
            Text("Ship \(index + 1)")
                .font(.body.weight(.semibold))
                .frame(minWidth: 56, alignment: .leading)

            VStack(alignment: .leading, spacing: 2) {
                Text("Capacity: \(ship.kind.capacity)")
                Text("Loaded: \(ship.cargo.count)/\(ship.kind.capacity)")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            Spacer(minLength: 4)

            if ship.cargo.isEmpty {
                Text("Empty")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                HStack(spacing: 6) {
                    ForEach(0..<ship.cargo.count, id: \.self) { cubeIdx in
                        let cube = ship.cargo[cubeIdx]
                        GoodsCubeIndicator(good: cube.good)
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
}

/// Small indicator showing a goods type with its color.
private struct GoodsCubeIndicator: View {
    let good: GoodType

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(goodColor)
                .frame(width: 14, height: 14)

            Text(goodName)
                .font(.caption)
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

    private var goodName: String {
        switch good {
        case .sugar: "Sugar"
        case .indigo: "Indigo"
        case .spices: "Spices"
        case .tea: "Tea"
        case .silk: "Silk"
        case .lumber: "Lumber"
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
