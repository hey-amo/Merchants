import SwiftUI
import MerchantsGame

/// Displays the visible card in each marketplace slot.
struct MarketplaceView: View {
    let marketplace: Marketplace?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Marketplace")
                .font(.headline)
                .padding(.horizontal)

            if let marketplace {
                let cards = marketplace.visibleCards
                Grid(horizontalSpacing: 10, verticalSpacing: 10) {
                    ForEach(0..<3, id: \.self) { row in
                        GridRow {
                            ForEach(0..<2, id: \.self) { column in
                                let slot = row * 2 + column
                                let name = cards.indices.contains(slot) ? goodName(cards[slot].good) : "Empty"
                                VStack(spacing: 6) {
                                    Text("Slot \(slot + 1)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text(name)
                                        .font(.subheadline.weight(.semibold))
                                        .multilineTextAlignment(.center)
                                }
                                .frame(maxWidth: .infinity, minHeight: 60)
                                .padding(.vertical, 6)
                                .background(Color.gray.opacity(0.2), in: RoundedRectangle(cornerRadius: 8))
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel("Slot \(slot + 1): \(name)")
                                .accessibilityIdentifier("market.slot.\(slot + 1)")
                            }
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom)
            } else {
                Text("Marketplace unavailable")
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                    .padding(.bottom)
            }
        }
        .background(Color.gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
        .padding()
    }
}

#Preview {
    MarketplaceView(marketplace: nil)
}
